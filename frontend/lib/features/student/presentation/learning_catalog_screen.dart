import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../data/learning_repository.dart';
import '../domain/learning_course.dart';
import 'course_detail_screen.dart';
import 'learning_path_screen.dart';

class LearningCatalogScreen extends ConsumerStatefulWidget {
  const LearningCatalogScreen({super.key});

  @override
  ConsumerState<LearningCatalogScreen> createState() =>
      _LearningCatalogScreenState();
}

class _LearningCatalogScreenState extends ConsumerState<LearningCatalogScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coursesAsync = ref.watch(allCoursesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE), // Ultra light blue-grey
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              backgroundColor: Colors.white,
              title: Text(
                'Learning Hub',
                style: GoogleFonts.outfit(
                  color: AppTheme.textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
              centerTitle: false,
              elevation: 0,
              pinned: true,
              floating: true,
              actions: [
                IconButton(
                  icon: const Icon(Icons.search, color: Colors.black),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.bookmark_border, color: Colors.black),
                  onPressed: () {},
                ),
              ],
              bottom: TabBar(
                controller: _tabController,
                labelColor: AppTheme.primaryColor,
                labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                unselectedLabelColor: Colors.grey,
                indicatorColor: AppTheme.primaryColor,
                indicatorWeight: 3,
                tabs: const [
                  Tab(text: 'Discover'),
                  Tab(text: 'My Learning'),
                ],
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [_buildDiscoverTab(coursesAsync), _buildMyLearningTab()],
        ),
      ),
    );
  }

  Widget _buildDiscoverTab(AsyncValue<List<LearningCourse>> coursesAsync) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Hero Carousel (Featured)
          SizedBox(
            height: 240,
            child: PageView.builder(
              controller: PageController(viewportFraction: 0.9),
              itemCount: 3,
              padEnds: false,
              itemBuilder: (context, index) {
                return _buildHeroCard(index);
              },
            ),
          ),

          const SizedBox(height: 24),

          // 2. Categories
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Categories',
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 100,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: [
                _buildCategoryPill('Technology', Icons.code, Colors.blue),
                _buildCategoryPill('Business', Icons.trending_up, Colors.green),
                _buildCategoryPill('Design', Icons.brush, Colors.pink),
                _buildCategoryPill(
                  'Finance',
                  Icons.attach_money,
                  Colors.orange,
                ),
                _buildCategoryPill('Soft Skills', Icons.mic, Colors.purple),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // 3. Trending Courses
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Trending Now',
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(onPressed: () {}, child: Text('See All')),
              ],
            ),
          ),
          SizedBox(
            height: 280,
            child: coursesAsync.when(
              data: (courses) => ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                scrollDirection: Axis.horizontal,
                itemCount: courses.length,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (context, index) =>
                    _buildCourseCard(context, courses[index]),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(child: Text('Error: $e')),
            ),
          ),

          const SizedBox(height: 32),

          // 4. New Arrivals (Vertical List)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'New & Noteworthy',
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          coursesAsync.when(
            data: (courses) => ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: courses.take(3).length,
              itemBuilder: (context, index) =>
                  _buildWideCourseCard(context, courses[index]),
            ),
            loading: () => const SizedBox(),
            error: (_, __) => const SizedBox(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(int index) {
    final gradients = [
      [Color(0xFF667EEA), Color(0xFF764BA2)],
      [Color(0xFF89F7FE), Color(0xFF66A6FF)],
      [Color(0xFFFA709A), Color(0xFFFEE140)],
    ];
    final titles = [
      "Master Full Stack\nDevelopment",
      "Digital Marketing\nZero to Hero",
      "Design Systems\nwith Figma",
    ];

    return Container(
      margin: const EdgeInsets.only(right: 16, top: 24, bottom: 8),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(colors: gradients[index % 3]),
        boxShadow: [
          BoxShadow(
            color: gradients[index % 3][0].withOpacity(0.3),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'PREMIUM',
              style: GoogleFonts.outfit(
                fontSize: 10,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            titles[index % 3],
            style: GoogleFonts.outfit(
              fontSize: 28,
              color: Colors.white,
              fontWeight: FontWeight.bold,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {},
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
            ),
            child: const Text('Explore Now'),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryPill(String name, IconData icon, Color color) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  Widget _buildCourseCard(BuildContext context, LearningCourse course) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CourseDetailScreen(course: course)),
      ),
      child: Container(
        width: 220,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  color: Colors.grey[200],
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      Color(
                        (course.title.hashCode * 0xFFFFFF).toInt(),
                      ).withOpacity(0.9),
                      Color(
                        ((course.title.hashCode + 1) * 0xFFFFFF).toInt(),
                      ).withOpacity(0.7),
                    ],
                  ),
                ),
                child: Center(
                  child: Text(
                    course.category,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.star_rounded, size: 14, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text(
                          '${course.rating}',
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          course.difficulty,
                          style: GoogleFonts.outfit(
                            fontSize: 10,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      course.title,
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Text(
                      course.price == 0 ? 'Free' : '₹${course.price}',
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWideCourseCard(BuildContext context, LearningCourse course) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey[200],
              gradient: LinearGradient(
                colors: [
                  Color(
                    (course.title.hashCode * 0xFFFFFF).toInt(),
                  ).withOpacity(0.7),
                  Color(
                    ((course.title.hashCode + 1) * 0xFFFFFF).toInt(),
                  ).withOpacity(0.5),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.category,
                  style: GoogleFonts.outfit(
                    fontSize: 10,
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  course.title,
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'By ${course.providerName}',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: Colors.grey[400],
          ),
        ],
      ),
    );
  }

  Widget _buildMyLearningTab() {
    final myCoursesAsync = ref.watch(myLearningProvider);

    return myCoursesAsync.when(
      data: (courses) {
        if (courses.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.school_outlined, size: 80, color: Colors.grey[300]),
                const SizedBox(height: 24),
                Text(
                  'Your Journey Starts Here',
                  style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Enroll in a course to start building your skills.',
                  style: GoogleFonts.outfit(color: Colors.grey),
                ),
                const SizedBox(height: 24),
                FilledButton.tonal(
                  onPressed: () => _tabController.animateTo(0),
                  child: Text('Browse Courses'),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(24),
          itemCount: courses.length,
          itemBuilder: (context, index) =>
              _buildWideCourseCard(context, courses[index]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Error: $e')),
    );
  }
}
