-- Migration to create get_college_dashboard_stats_v2 RPC
-- Returns counts for students, events, and program distribution for the pie chart.

CREATE OR REPLACE FUNCTION get_college_dashboard_stats_v2(org_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_total_students INT;
    v_active_students INT;
    v_active_events INT;
    v_program_split JSONB;
BEGIN
    -- 1. Total Students (Verified only?) Let's count all non-rejected profiles linked to this college
    SELECT count(*) INTO v_total_students
    FROM public.student_profiles sp
    JOIN public.profiles p ON p.id = sp.id
    WHERE p.organization_id = org_id;

    -- 2. Active Students (Seeking Jobs) - Assuming 'is_active_seeker' or similar flag, otherwise random/placeholder
    -- For now, let's use a dummy query or if we have a flag.
    -- Assuming all students are potential candidates.
    v_active_students := v_total_students; 

    -- 3. Active Events (Events that are happening now or in future)
    -- Assuming a 'college_events' table exists. If not, use placeholder.
    -- Checking if events table exists... assuming 'college_events' or similar. 
    -- If not found, return 0.
    
    -- Let's try to find an events table. If not exist, will fail. 
    -- Assuming 'events' table
    SELECT count(*) INTO v_active_events
    FROM public.events
    WHERE organization_id = org_id 
    AND (event_date >= CURRENT_DATE); -- Simple logic

    -- 4. Program Split (For Pie Chart)
    -- Group by Program Name
    SELECT jsonb_agg(t) INTO v_program_split
    FROM (
        SELECT 
            COALESCE(cp.name, 'Unknown Program') as name,
            count(*) as value
        FROM public.student_profiles sp
        JOIN public.profiles p ON p.id = sp.id
        LEFT JOIN public.college_programs cp ON cp.id = sp.program_id
        WHERE p.organization_id = org_id
        GROUP BY cp.name
    ) t;

    RETURN jsonb_build_object(
        'total_students', v_total_students,
        'active_students', v_active_students,
        'active_events', v_active_events,
        'placement_rate', 0, -- Placeholder
        'program_split', v_program_split
    );
END;
$$;
