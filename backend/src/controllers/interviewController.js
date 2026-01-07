const supabaseAdmin = require('../config/supabaseAdmin');

// Simple Scoring Logic (Rule-Based)
const calculateScore = (transcript, durationSeconds, category, keywords) => {
    let score = {
        structure: 0,
        content: 0,
        confidence: 0,
        total: 0
    };

    // 1. Confidence (Proxy: Duration & Flow)
    // Ideal answer length: 60s - 180s
    if (durationSeconds < 30) {
        score.confidence = 4; // Too short
    } else if (durationSeconds >= 30 && durationSeconds < 60) {
        score.confidence = 7;
    } else if (durationSeconds >= 60 && durationSeconds <= 180) {
        score.confidence = 9;
    } else {
        score.confidence = 8; // Bit long
    }

    // 2. Content (Keyword Matching)
    // keywords: array of strings expected in the answer
    let matchedKeywords = [];
    if (keywords && keywords.length > 0 && transcript) {
        const lowerTranscript = transcript.toLowerCase();
        matchedKeywords = keywords.filter(k => lowerTranscript.includes(k.toLowerCase()));
        const matchPercentage = matchedKeywords.length / keywords.length;

        if (matchPercentage > 0.8) score.content = 10;
        else if (matchPercentage > 0.5) score.content = 8;
        else if (matchPercentage > 0.2) score.content = 5;
        else score.content = 3;
    } else {
        // Fallback if no keywords provided or transcript missing
        score.content = 5;
    }

    // 3. Structure (Basic Length/Sentence check)
    if (transcript && transcript.split('.').length > 3) {
        score.structure = 8;
    } else {
        score.structure = 5;
    }

    // Calculate Total (Weighted)
    // Content: 40%, Confidence: 30%, Structure: 30%
    score.total = Math.round(
        (score.content * 4) + (score.confidence * 3) + (score.structure * 3)
    ); // Result is out of 100 directly effectively (e.g. 10*4 + 10*3 + 10*3 = 100)

    // Feedback Generation
    let feedback = [];
    if (score.total > 80) feedback.push("Excellent answer! Great coverage of key points.");
    else if (score.total > 60) feedback.push("Good attempt. Try to include more specific technical terms.");
    else feedback.push("Needs improvement. Focus on structuring your answer and covering key topics.");

    if (durationSeconds < 30) feedback.push("Your answer was a bit too short. Elaborate more.");

    return { score, feedback: feedback.join(' ') };
};

exports.submitInterview = async (req, res) => {
    try {
        const { studentId, questionId, videoUrl, duration, transcript, categoryName } = req.body;

        if (!studentId || !questionId) {
            return res.status(400).json({ error: 'Missing studentId or questionId' });
        }

        // Fetch question details to get expected keywords
        const { data: questionData, error: qError } = await supabaseAdmin
            .from('interview_questions')
            .select('*')
            .eq('id', questionId)
            .single();

        if (qError) {
            console.error('Error fetching question:', qError);
            // Proceed with defaults if question not found (edge case)
        }

        const keywords = questionData?.expected_keywords || [];

        // Calculate Score
        const { score, feedback } = calculateScore(transcript, duration, categoryName, keywords);

        // Save to Database
        const { data, error } = await supabaseAdmin
            .from('student_interviews')
            .insert([
                {
                    student_id: studentId,
                    question_id: questionId,
                    video_url: videoUrl,
                    duration_seconds: duration,
                    score_json: score,
                    ai_feedback: feedback,
                    status: 'Evaluated'
                }
            ])
            .select();

        if (error) {
            console.error('Supabase Insert Error:', error); // Debug log
            throw error;
        }

        res.status(200).json({ success: true, data: data[0], score: score, feedback: feedback });

    } catch (error) {
        console.error('Interview Submission Error:', error);
        res.status(500).json({ error: 'Failed to process interview submission' });
    }
};

exports.getStudentHistory = async (req, res) => {
    try {
        const { studentId } = req.params;

        const { data, error } = await supabaseAdmin
            .from('student_interviews')
            .select(`
                *,
                interview_questions (
                    question_text,
                    difficulty,
                    interview_categories ( name )
                )
            `)
            .eq('student_id', studentId)
            .order('created_at', { ascending: false });

        if (error) throw error;

        res.status(200).json({ success: true, data: data });

    } catch (error) {
        res.status(500).json({ error: error.message });
    }
}
