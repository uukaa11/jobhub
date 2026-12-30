
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'package:latlong2/latlong.dart';
import 'location_picker.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const JobHubApp());
}

const Color blue = Color(0xFF1769FF);
const Color bg = Color(0xFFF5F7FB);

// APP

class JobHubApp extends StatelessWidget {
  const JobHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'JobHub',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        scaffoldBackgroundColor: bg,
      ),
      home: const HomePage(),
    );
  }
}

// JOB MODEL

class Job {
  final int id;
  final String company;
  final String position;
  final String salary;
  final String category;
  final String location;
  final String description;

  const Job({
    required this.id,
    required this.company,
    required this.position,
    required this.salary,
    required this.category,
    required this.location,
    required this.description,
  });
}

const List<Job> jobs = [
  Job(
    id: 1,
    company: 'JobHub',
    position: 'Агуулахын ажил',
    salary: '100,000 ₮ / өдөр',
    category: 'Үйлчилгээ',
    location: 'Баянзүрх дүүрэг',
    description:
        'Агуулахын бараа бүтээгдэхүүн ангилах, өрөх ажил. Өдрийн хөлс 100,000 төгрөг.',
  ),
  Job(
    id: 2,
    company: 'JobHub',
    position: 'Ачигч',
    salary: '120,000 ₮ / өдөр',
    category: 'Тээвэр',
    location: 'Сүхбаатар дүүрэг',
    description:
        'Бараа ачих, буулгах түр ажил. Өдрийн хөлс 120,000 төгрөг.',
  ),
];

// HOME PAGE

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;
  String selectedCategory = 'Бүгд';
  String searchText = '';

  final Set<int> favorites = {};
  final TextEditingController searchController =
      TextEditingController();

  void toggleFavorite(int id) {
    setState(() {
      if (favorites.contains(id)) {
        favorites.remove(id);
      } else {
        favorites.add(id);
      }
    });
  }

  List<Job> get filteredJobs {
    return jobs.where((job) {
      final categoryMatch =
          selectedCategory == 'Бүгд' ||
          job.category == selectedCategory;

      final query = searchText.toLowerCase().trim();

      final searchMatch =
          job.position.toLowerCase().contains(query) ||
          job.company.toLowerCase().contains(query) ||
          job.location.toLowerCase().contains(query);

      final favoriteMatch =
          currentIndex != 2 || favorites.contains(job.id);

      return categoryMatch && searchMatch && favoriteMatch;
    }).toList();
  }

  void openJob(Job job) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => JobDetailPage(
          job: job,
          isFavorite: favorites.contains(job.id),
          onFavorite: () => toggleFavorite(job.id),
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void goHome() {
    setState(() {
      currentIndex = 0;
      selectedCategory = 'Бүгд';
      searchText = '';
      searchController.clear();
    });
  }

  void openEmployerRegistration() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const EmployerRegistrationPage(),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // SEARCH

  Widget searchBox() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF183B78).withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: TextField(
        controller: searchController,
        onChanged: (value) {
          setState(() {
            searchText = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Ажил, байршил хайх...',
          prefixIcon: const Icon(
            Icons.search,
            color: Color(0xFF53658F),
            size: 28,
          ),
          suffixIcon: searchText.isEmpty
              ? null
              : IconButton(
                  onPressed: () {
                    searchController.clear();
                    setState(() {
                      searchText = '';
                    });
                  },
                  icon: const Icon(Icons.close),
                ),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 19),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide: const BorderSide(color: blue),
          ),
        ),
      ),
    );
  }

  // HOME HERO

  Widget homeHero() {
    final screenWidth = MediaQuery.of(context).size.width;
final isMobile = screenWidth < 600;
    return SizedBox(
      height: isMobile ? 330 : 410,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF06296E),
                  Color(0xFF087BFA),
                ],
              ),
            ),
            child: Image.asset(
              'assets/images/jobhub_wallpaper.png',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, error, stack) {
                return const SizedBox.expand();
              },
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  const Color(0xFF002B78)
                      .withValues(alpha: 0.78),
                  const Color(0xFF004CC0)
                      .withValues(alpha: 0.25),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
  isMobile ? 16 : 22,
  12,
  isMobile ? 14 : 18,
  25,
),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'JobHub',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isMobile ? 30 : 39,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.5,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Мэдэгдэл удахгүй нээгдэнэ.',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.notifications,
                          color: Colors.white,
                          size: 29,
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    'Ажил олно. Хөлсөө авна.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: isMobile ? 25 : 45),
                  const Text(
                    'Өнөөдөр ажиллаад,',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isMobile ? 21 : 27,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Text(
                    'өнөөдөр мөнгөө ол!',
                    style: TextStyle(
                      color: Color(0xFFFFD21F),
                      fontSize: isMobile ? 23 : 29,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const HeroBenefit(text: 'Шуурхай захиалга'),
                  const HeroBenefit(text: 'Баталгаатай хөлс'),
                  const HeroBenefit(text: 'Итгэлтэй зуучлал'),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SECTION TITLE

  Widget sectionTitle() {
    return Row(
      children: [
        const Icon(
          Icons.local_fire_department,
          color: blue,
          size: 31,
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: Text(
            'Өнөөдөр нээлттэй ажлууд',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        TextButton(
          onPressed: () {
            setState(() {
              currentIndex = 1;
            });
          },
          child: const Text(
            'Бүгдийг харах  ›',
            style: TextStyle(color: blue),
          ),
        ),
      ],
    );
  }

  // HOME JOBS

  Widget homeJobs() {
    final items = filteredJobs;
    final screenWidth = MediaQuery.of(context).size.width;

    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text('Одоогоор нээлттэй ажлын зар алга.'),
        ),
      );
    }

    final columns = screenWidth < 600
        ? 2
        : screenWidth < 1000
            ? 3
            : 4;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: screenWidth < 600 ? 0.68 : 0.72,
      ),
      itemBuilder: (context, index) {
        final job = items[index];

        return JobCard(
          job: job,
          isFavorite: favorites.contains(job.id),
          onTap: () => openJob(job),
          onFavorite: () => toggleFavorite(job.id),
          compact: true,
        );
      },
    );
  }

  // CATEGORIES

  Widget categorySection() {
    final categories = [
      {'name': 'Бүгд', 'icon': Icons.apps},
      {'name': 'Барилга', 'icon': Icons.construction},
      {
        'name': 'Үйлдвэр',
        'icon': Icons.precision_manufacturing
      },
      {'name': 'Уул уурхай', 'icon': Icons.engineering},
      {'name': 'Үйлчилгээ', 'icon': Icons.restaurant},
      {'name': 'Тээвэр', 'icon': Icons.local_shipping},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ажлын ангилал',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: categories.map((category) {
            final name = category['name'] as String;
            final icon = category['icon'] as IconData;

            return CategoryItem(
              icon,
              name,
              selectedCategory == name,
              () {
                setState(() {
                  selectedCategory = name;
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  // HOME CONTENT

  Widget homeContent() {
    final screenWidth = MediaQuery.of(context).size.width;
final isMobile = screenWidth < 600;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          homeHero(),
          Transform.translate(
            offset: const Offset(0, -27),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  searchBox(),
                  const SizedBox(height: 17),

                  // JOB SEEKER BUTTON

                  SizedBox(
                    width: double.infinity,
                    height: isMobile ? 52 : 61,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          currentIndex = 1;
                        });
                      },
                      icon: const Icon(Icons.work, size: 25),
                      label: const Text(
                        'Өдрийн ажил хайх',
                        style: TextStyle(
                          fontSize: isMobile ? 16 : 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: blue,
                        foregroundColor: Colors.white,
                        elevation: 5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // EMPLOYER BUTTON

                  SizedBox(
                    width: double.infinity,
                    height: isMobile ? 52 : 61,
                    child: OutlinedButton.icon(
                      onPressed: openEmployerRegistration,
                      icon: const Icon(
                        Icons.business_center,
                        size: 25,
                      ),
                      label: const Text(
                        'Ажил олгогч — Зар оруулах',
                        style: TextStyle(
                          fontSize: isMobile ? 14 : 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: blue,
                        backgroundColor: Colors.white,
                        side: const BorderSide(
                          color: blue,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  sectionTitle(),
                  const SizedBox(height: 9),
                  homeJobs(),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3ECFF),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.verified_user,
                          color: Color(0xFF16B879),
                          size: 30,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Ажил дууссаны дараа хөлсөө авна',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(Icons.chevron_right, color: blue),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // JOB LIST

  Widget listContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: goHome,
                icon: const Icon(Icons.arrow_back),
              ),
              Expanded(
                child: Text(
                  currentIndex == 2
                      ? 'Хадгалсан ажлууд'
                      : 'Ажил хайх',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (currentIndex != 2) ...[
            searchBox(),
            const SizedBox(height: 22),
            categorySection(),
            const SizedBox(height: 25),
          ],
          Text(
            '${filteredJobs.length} ажлын зар',
            style: const TextStyle(
              color: blue,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          if (filteredJobs.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(35),
                child: Text('Одоогоор ажлын зар олдсонгүй.'),
              ),
            ),
          ...filteredJobs.map(
            (job) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: JobCard(
                job: job,
                isFavorite: favorites.contains(job.id),
                onTap: () => openJob(job),
                onFavorite: () => toggleFavorite(job.id),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // MAIN BUILD

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FF),
      body: currentIndex == 3
          ? const ProfilePage()
          : currentIndex == 0
              ? homeContent()
              : listContent(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: blue,
        unselectedItemColor: const Color(0xFF66708F),
        backgroundColor: Colors.white,
        onTap: (index) {
          setState(() {
            currentIndex = index;

            if (index != 1) {
              searchText = '';
              searchController.clear();
            }

            selectedCategory = 'Бүгд';
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Нүүр',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Ажил хайх',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: 'Хадгалсан',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Профайл',
          ),
        ],
      ),
    );
  }
}

// HERO BENEFIT

class HeroBenefit extends StatelessWidget {
  final String text;

  const HeroBenefit({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle,
            color: Color(0xFFFFD21F),
            size: 23,
          ),
          const SizedBox(width: 9),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// CATEGORY ITEM

class CategoryItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const CategoryItem(
    this.icon,
    this.title,
    this.selected,
    this.onTap, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 105,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: selected
              ? blue.withValues(alpha: 0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? blue : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: blue, size: 27),
            const SizedBox(height: 7),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// JOB CARD

class JobCard extends StatelessWidget {
  final Job job;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final bool compact;

  const JobCard({
    super.key,
    required this.job,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final String jobImage = job.id == 1
        ? 'assets/images/warehouse_workers.png'
        : 'assets/images/delivery_worker.png';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(compact ? 10 : 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFE5EAF5),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (!compact)
                    const CircleAvatar(
                      radius: 17,
                      backgroundColor: Color(0xFFEAF0FF),
                      child: Icon(Icons.business, color: blue),
                    ),
                  if (!compact) const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      job.company,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    padding: EdgeInsets.zero,
                    onPressed: onFavorite,
                    icon: Icon(
                      isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: isFavorite ? Colors.red : Colors.grey,
                      size: 21,
                    ),
                  ),
                ],
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Image.asset(
                  jobImage,
                  width: double.infinity,
                  height: compact ? 105 : 160,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: compact ? 105 : 160,
                      width: double.infinity,
                      color: const Color(0xFFEAF0FF),
                      child: const Icon(
                        Icons.work,
                        size: 40,
                        color: blue,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Text(
                job.position,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 14 : 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 15,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      job.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                job.salary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: blue,
                  fontSize: compact ? 13 : 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (!compact) ...[
                const SizedBox(height: 9),
                Text(
                  job.category,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: compact ? 35 : 39,
                child: ElevatedButton(
                  onPressed: onTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    compact ? 'Дэлгэрэнгүй ›' : 'Захиалах  ›',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// JOB DETAIL

class JobDetailPage extends StatefulWidget {
  final Job job;
  final bool isFavorite;
  final VoidCallback onFavorite;

  const JobDetailPage({
    super.key,
    required this.job,
    required this.isFavorite,
    required this.onFavorite,
  });

  @override
  State<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage> {
  late bool saved;

  @override
  void initState() {
    super.initState();
    saved = widget.isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ажлын дэлгэрэнгүй'),
        actions: [
          IconButton(
            onPressed: () {
              widget.onFavorite();
              setState(() {
                saved = !saved;
              });
            },
            icon: Icon(
              saved ? Icons.favorite : Icons.favorite_border,
              color: saved ? Colors.red : Colors.grey,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(
              radius: 32,
              backgroundColor: Color(0xFFEAF0FF),
              child: Icon(
                Icons.business,
                size: 35,
                color: blue,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              job.position,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              job.company,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              job.salary,
              style: const TextStyle(
                color: blue,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 35),
            const Text(
              'Ажлын мэдээлэл',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            Text('Байршил: ${job.location}'),
            const SizedBox(height: 10),
            Text('Ангилал: ${job.category}'),
            const SizedBox(height: 20),
            const Text(
              'Ажлын байрны тодорхойлолт',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(job.description),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Анкет илгээх хэсгийг дараагийн шатанд холбоно.',
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: blue,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'Ажилд хүсэлт илгээх',
                  style: TextStyle(fontSize: 17),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// PROFILE


class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final idController = TextEditingController();
  final phoneController = TextEditingController();

  bool loading = false;
  bool loggedIn = false;
  bool obscurePassword = true;

  Map<String, dynamic>? userData;

  @override
  void dispose() {
    idController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  InputDecoration decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: blue),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Future<void> login() async {
    if (loading) return;

    final id = idController.text.trim().toUpperCase();
    final phone = phoneController.text.trim();

    if (id.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID болон утасны дугаараа оруулна уу.'),
        ),
      );
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      final result = await FirebaseFirestore.instance
          .collection('job_seekers')
          .where('jobSeekerId', isEqualTo: id)
          .limit(1)
          .get();

      if (!mounted) return;

      if (result.docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Бүртгэлтэй ID олдсонгүй.'),
          ),
        );
        return;
      }

      final data = result.docs.first.data();
      final registeredPhone = (data['phone'] ?? '').toString().trim();

      if (registeredPhone != phone) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Утасны дугаар буруу байна.'),
          ),
        );
        return;
      }

      setState(() {
        userData = data;
        loggedIn = true;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Нэвтрэхэд алдаа гарлаа: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  void logout() {
    setState(() {
      loggedIn = false;
      userData = null;
      idController.clear();
      phoneController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loggedIn && userData != null) {
      return buildProfile();
    }

    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const SizedBox(height: 35),
        const CircleAvatar(
          radius: 45,
          backgroundColor: Color(0xFFEAF0FF),
          child: Icon(
            Icons.person,
            size: 50,
            color: blue,
          ),
        ),
        const SizedBox(height: 20),
        const Center(
          child: Text(
            'Ажил хайгчийн нэвтрэх хэсэг',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Center(
          child: Text(
            'Байгууллагаас олгосон ID болон утасны дугаараа ашиглан нэвтэрнэ үү.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(height: 35),
        TextField(
          controller: idController,
          textCapitalization: TextCapitalization.characters,
          decoration: decoration(
            'Ажил хайгчийн ID (JH0001)',
            Icons.badge_outlined,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          obscureText: obscurePassword,
          decoration: decoration(
            'Утасны дугаар / Нууц үг',
            Icons.phone_android,
          ).copyWith(
            suffixIcon: IconButton(
              icon: Icon(
                obscurePassword
                    ? Icons.visibility_off
                    : Icons.visibility,
              ),
              onPressed: () {
                setState(() {
                  obscurePassword = !obscurePassword;
                });
              },
            ),
          ),
        ),
        const SizedBox(height: 25),
        SizedBox(
          height: 54,
          child: ElevatedButton(
            onPressed: loading ? null : login,
            style: ElevatedButton.styleFrom(
              backgroundColor: blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: loading
                ? const CircularProgressIndicator(
                    color: Colors.white,
                  )
                : const Text(
                    'Нэвтрэх',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 25),
        const Center(
          child: Text(
            'Та бүртгэлгүй бол байгууллагад хандана уу.',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildProfile() {
    final name = userData?['name'] ?? '';
    final profession = userData?['profession'] ?? '';
    final phone = userData?['phone'] ?? '';
    final address = userData?['address'] ?? '';
    final id = userData?['jobSeekerId'] ?? '';

    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const SizedBox(height: 25),
        const CircleAvatar(
          radius: 45,
          backgroundColor: Color(0xFFEAF0FF),
          child: Icon(
            Icons.person,
            size: 50,
            color: blue,
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: Text(
            name.toString(),
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            id.toString(),
            style: const TextStyle(color: Colors.grey),
          ),
        ),
        const SizedBox(height: 30),
        ProfileOption(
          icon: Icons.person_outline,
          title: 'Мэргэжил: $profession',
          onTap: () {},
        ),
        ProfileOption(
          icon: Icons.phone,
          title: 'Утас: $phone',
          onTap: () {},
        ),
        ProfileOption(
          icon: Icons.location_on_outlined,
          title: 'Хаяг: $address',
          onTap: () {},
        ),
        ProfileOption(
          icon: Icons.work_outline,
          title: 'Миний хүсэлтүүд',
          onTap: () {},
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: logout,
          icon: const Icon(Icons.logout),
          label: const Text('Гарах'),
        ),
      ],
    );
  }
}

class ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const ProfileOption({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      child: ListTile(
        leading: Icon(icon, color: blue),
        title: Text(title),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }
}


// REGISTRATION SUCCESS

class RegistrationSuccessPage extends StatelessWidget {
  final String name;
  final DateTime meetingDate;

  const RegistrationSuccessPage({
    super.key,
    required this.name,
    required this.meetingDate,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Бүртгэлийн мэдээлэл'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 85,
              ),
              const SizedBox(height: 20),
              const Text(
                'Бүртгэл амжилттай!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text('$name, таны хүсэлтийг хүлээн авлаа.'),
              const SizedBox(height: 12),
              Text(
                'Уулзах өдөр: ${meetingDate.year}-${meetingDate.month}-${meetingDate.day}',
              ),
              const SizedBox(height: 15),
              const Chip(
                avatar: Icon(Icons.pending_actions),
                label: Text('Уулзалт хүлээж байна'),
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: () => Navigator.popUntil(
                  context,
                  (route) => route.isFirst,
                ),
                child: const Text('Нүүр хуудас руу буцах'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================================================
// EMPLOYER REGISTRATION
// ==================================================


class EmployerRegistrationPage extends StatefulWidget {
  const EmployerRegistrationPage({super.key});

  @override
  State<EmployerRegistrationPage> createState() =>
      _EmployerRegistrationPageState();
}

class _EmployerRegistrationPageState
    extends State<EmployerRegistrationPage> {
  final formKey = GlobalKey<FormState>();

  final company = TextEditingController();
  final contact = TextEditingController();
  final phone = TextEditingController();
  final additionalInfo = TextEditingController();

  String employerType = 'Байгууллага';
  String? selectedDistrict;
  String? selectedKhoroo;
  bool submitting = false;

  final Map<String, int> districtKhorooCounts = {
    'Баянгол дүүрэг': 34,
    'Баянзүрх дүүрэг': 43,
    'Багануур дүүрэг': 5,
    'Багахангай дүүрэг': 2,
    'Налайх дүүрэг': 8,
    'Сонгинохайрхан дүүрэг': 43,
    'Сүхбаатар дүүрэг': 20,
    'Хан-Уул дүүрэг': 25,
    'Чингэлтэй дүүрэг': 24,
  };

  @override
  void dispose() {
    company.dispose();
    contact.dispose();
    phone.dispose();
    additionalInfo.dispose();
    super.dispose();
  }

  InputDecoration fieldDecoration(
    String label,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: blue),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE5EAF5),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: blue),
      ),
    );
  }

  Future<void> registerEmployer() async {
    if (submitting) return;
    if (!formKey.currentState!.validate()) return;

    if (selectedDistrict == null || selectedKhoroo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Дүүрэг болон хороогоо сонгоно уу.'),
        ),
      );
      return;
    }

    setState(() => submitting = true);

    try {
      final result = await FirebaseFirestore.instance
          .collection('employers')
          .add({
        'employerType': employerType,
        'company': company.text.trim(),
        'contact': contact.text.trim(),
        'phone': phone.text.trim(),
        'district': selectedDistrict,
        'khoroo': selectedKhoroo,
        'address': '$selectedDistrict, $selectedKhoroo',
        'additionalInfo': additionalInfo.text.trim(),
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => EmployerPostJobPage(
            employerId: result.id,
            companyName: company.text.trim(),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Алдаа гарлаа: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final khoroos = selectedDistrict == null
        ? <String>[]
        : List.generate(
            districtKhorooCounts[selectedDistrict]!,
            (index) => '${index + 1}-р хороо',
          );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ажил олгогчийн бүртгэл'),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 10),
            const CircleAvatar(
              radius: 42,
              backgroundColor: Color(0xFFEAF0FF),
              child: Icon(
                Icons.business_center,
                size: 43,
                color: blue,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Ажил олгогчоор бүртгүүлэх',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Мэдээллээ оруулаад ажилтнаа хайж эхлээрэй.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 28),

            DropdownButtonFormField<String>(
              initialValue: employerType,
              decoration: fieldDecoration(
                'Бүртгэлийн төрөл',
                Icons.business,
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Байгууллага',
                  child: Text('Байгууллага'),
                ),
                DropdownMenuItem(
                  value: 'Хувь хүн',
                  child: Text('Хувь хүн'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => employerType = value);
                }
              },
            ),

            const SizedBox(height: 15),

            TextFormField(
              controller: company,
              decoration: fieldDecoration(
                employerType == 'Байгууллага'
                    ? 'Байгууллагын нэр'
                    : 'Овог, нэр',
                Icons.business,
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Нэрээ оруулна уу'
                      : null,
            ),

            const SizedBox(height: 15),

            TextFormField(
              controller: contact,
              decoration: fieldDecoration(
                'Холбоо барих хүний нэр',
                Icons.person,
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Нэрээ оруулна уу'
                      : null,
            ),

            const SizedBox(height: 15),

            TextFormField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: fieldDecoration(
                'Утасны дугаар',
                Icons.phone,
              ),
              validator: (value) {
                if (value == null || value.trim().length < 8) {
                  return 'Утасны дугаараа зөв оруулна уу';
                }
                return null;
              },
            ),

            const SizedBox(height: 24),

            const Text(
              'Байршлын мэдээлэл',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            DropdownButtonFormField<String>(
              initialValue: selectedDistrict,
              isExpanded: true,
              decoration: fieldDecoration(
                'Дүүрэг сонгох',
                Icons.location_city,
              ),
              hint: const Text('Дүүргээ сонгоно уу'),
              items: districtKhorooCounts.keys.map((district) {
                return DropdownMenuItem(
                  value: district,
                  child: Text(district),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedDistrict = value;
                  selectedKhoroo = null;
                });
              },
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              initialValue: selectedKhoroo,
              isExpanded: true,
              decoration: fieldDecoration(
                'Хороо сонгох',
                Icons.location_on,
              ),
              hint: Text(
                selectedDistrict == null
                    ? 'Эхлээд дүүргээ сонгоно уу'
                    : 'Хороо сонгоно уу',
              ),
              items: khoroos.map((khoroo) {
                return DropdownMenuItem(
                  value: khoroo,
                  child: Text(khoroo),
                );
              }).toList(),
              onChanged: selectedDistrict == null
                  ? null
                  : (value) {
                      setState(() => selectedKhoroo = value);
                    },
            ),

            const SizedBox(height: 25),

            const Text(
              'Нэмэлт мэдээлэл',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            TextFormField(
              controller: additionalInfo,
              maxLines: 5,
              decoration: fieldDecoration(
                'Ямар ажил хийдэг, үйл ажиллагаа болон бусад дэлгэрэнгүй мэдээлэл...',
                Icons.description,
              ),
            ),

            const SizedBox(height: 28),

            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: submitting ? null : registerEmployer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: submitting
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text(
                        'Бүртгүүлээд үргэлжлүүлэх',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================================================
// EMPLOYER POST JOB
// ==================================================


class EmployerPostJobPage extends StatefulWidget {
  final String employerId;
  final String companyName;

  const EmployerPostJobPage({
    super.key,
    required this.employerId,
    required this.companyName,
  });

  @override
  State<EmployerPostJobPage> createState() =>
      _EmployerPostJobPageState();
}

class _EmployerPostJobPageState
    extends State<EmployerPostJobPage> {
  final formKey = GlobalKey<FormState>();

  final position = TextEditingController();
  final location = TextEditingController();
  LatLng? selectedCoordinates;
  final salary = TextEditingController();
  final people = TextEditingController();
  final duration = TextEditingController();
  final description = TextEditingController();

  final List<String> categories = [
    'Барилга',
    'Үйлдвэр',
    'Уул уурхай',
    'Үйлчилгээ',
    'Тээвэр',
    'Агуулах',
    'Хөдөө аж ахуй',
    'Бусад',
  ];

  String category = 'Барилга';
  DateTime? workDate;
  TimeOfDay? startTime;
  bool submitting = false;

  @override
  void dispose() {
    position.dispose();
    location.dispose();
    salary.dispose();
    people.dispose();
    duration.dispose();
    description.dispose();
    super.dispose();
  }

  InputDecoration fieldDecoration(
    String label,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: blue),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE5EAF5),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: blue),
      ),
    );
  }

  Future<void> chooseWorkDate() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );

    if (selected != null && mounted) {
      setState(() {
        workDate = selected;
      });
    }
  }

  Future<void> chooseStartTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );

    if (selected != null && mounted) {
      setState(() {
        startTime = selected;
      });
    }
  }
Future<void> chooseLocation() async {
  final result = await Navigator.push<SelectedJobLocation>(
    context,
    MaterialPageRoute(
      builder: (context) => LocationPicker(
        initialLocation: selectedCoordinates,
      ),
    ),
  );

  if (result != null && mounted) {
    setState(() {
      selectedCoordinates = result.coordinates;
      location.text = '${result.district}, ${result.khoroo}';
    });
  }
}
  Future<void> publishJob() async {
    if (submitting) return;
    if (!formKey.currentState!.validate()) return;

    if (workDate == null || startTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Ажиллах өдөр, эхлэх цагаа сонгоно уу.',
          ),
        ),
      );
      return;
    }

    if (selectedCoordinates == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Газрын зураг дээр байршлаа сонгоно уу.'),
        ),
      );
      return;
    }

    final salaryValue = int.tryParse(salary.text.trim());
    final peopleValue = int.tryParse(people.text.trim());

    if (salaryValue == null || peopleValue == null) return;

    setState(() {
      submitting = true;
    });

    try {
      final startTimeText =
          '${startTime!.hour.toString().padLeft(2, '0')}:'
          '${startTime!.minute.toString().padLeft(2, '0')}';

      await FirebaseFirestore.instance
          .collection('jobs')
          .add({
        'employerId': widget.employerId,
        'company': widget.companyName,
        'position': position.text.trim(),
        'category': category,
        'location': location.text.trim(),
        'latitude': selectedCoordinates!.latitude,
        'longitude': selectedCoordinates!.longitude,
        'salary': salaryValue,
        'salaryText': '${salaryValue.toString()} ₮ / өдөр',
        'people': peopleValue,
        'duration': duration.text.trim(),
        'description': description.text.trim(),
        'workDate': Timestamp.fromDate(workDate!),
        'startTime': startTimeText,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            icon: const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 55,
            ),
            title: const Text(
              'Зар амжилттай илгээгдлээ!',
            ),
            content: const Text(
              'Таны ажлын зар хянагдахаар илгээгдлээ. '
              'Зөвшөөрөгдсөний дараа ажил хайгчдад харагдана.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  Navigator.popUntil(
                    context,
                    (route) => route.isFirst,
                  );
                },
                child: const Text('Нүүр хуудас'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Зар оруулахад алдаа гарлаа: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ажлын зар оруулах'),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF0FF),
                borderRadius: BorderRadius.circular(17),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.business,
                      color: blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ажил олгогч',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          widget.companyName,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Ажлын мэдээлэл',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
              ),
            ),

            const SizedBox(height: 17),

            TextFormField(
              controller: position,
              decoration: fieldDecoration(
                'Ажлын нэр',
                Icons.work,
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Ажлын нэр оруулна уу'
                      : null,
            ),

            const SizedBox(height: 14),

            DropdownButtonFormField<String>(
              initialValue: category,
              decoration: fieldDecoration(
                'Ажлын ангилал',
                Icons.category,
              ),
              items: categories.map((item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    category = value;
                  });
                }
              },
            ),

            const SizedBox(height: 14),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: location,
                  readOnly: true,
                  decoration: fieldDecoration(
                    'Ажлын байршил',
                    Icons.location_on,
                  ).copyWith(
                    hintText: 'Газрын зураг дээр байршил сонгоно уу',
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Байршил сонгоно уу'
                          : null,
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final result = await Navigator.push<LatLng>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LocationPicker(
                          initialLocation: selectedCoordinates,
                        ),
                      ),
                    );

                    if (result != null && mounted) {
                      setState(() {
                        selectedCoordinates = result;
                        location.text =
                            'Байршил: ${result.latitude.toStringAsFixed(5)}, '
                            '${result.longitude.toStringAsFixed(5)}';
                      });
                    }
                  },
                  icon: const Icon(Icons.map),
                  label: const Text('Газрын зураг дээр сонгох'),
                ),
              ],
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: chooseWorkDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(
                workDate == null
                    ? 'Ажиллах өдөр сонгох'
                    : '${workDate!.year}-${workDate!.month.toString().padLeft(2, '0')}-${workDate!.day.toString().padLeft(2, '0')}',
              ),
            ),

            const SizedBox(height: 10),

            OutlinedButton.icon(
              onPressed: chooseStartTime,
              icon: const Icon(Icons.access_time),
              label: Text(
                startTime == null
                    ? 'Эхлэх цаг сонгох'
                    : startTime!.format(context),
              ),
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: duration,
              decoration: fieldDecoration(
                'Ажиллах хугацаа (жишээ: 8 цаг)',
                Icons.schedule,
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Ажиллах хугацаа оруулна уу'
                      : null,
            ),

            const SizedBox(height: 24),

            const Text(
              'Цалин болон хүний тоо',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: salary,
              keyboardType: TextInputType.number,
              decoration: fieldDecoration(
                'Нэг хүний хөлс (₮)',
                Icons.payments,
              ),
              validator: (value) {
                final number = int.tryParse(
                  value?.trim() ?? '',
                );

                if (number == null || number <= 0) {
                  return 'Зөв хөлс оруулна уу';
                }

                return null;
              },
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: people,
              keyboardType: TextInputType.number,
              decoration: fieldDecoration(
                'Шаардлагатай хүний тоо',
                Icons.people,
              ),
              validator: (value) {
                final number = int.tryParse(
                  value?.trim() ?? '',
                );

                if (number == null || number <= 0) {
                  return 'Хүний тоог зөв оруулна уу';
                }

                return null;
              },
            ),

            const SizedBox(height: 24),

            const Text(
              'Нэмэлт мэдээлэл',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: description,
              maxLines: 4,
              decoration: fieldDecoration(
                'Нэмэлт шаардлага, тайлбар',
                Icons.description,
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: submitting ? null : publishJob,
                icon: submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.publish),
                label: Text(
                  submitting
                      ? 'Илгээж байна...'
                      : 'Зар нийтлэх',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            const Text(
              'Таны зар эхлээд хяналтад орно. '
              'Зөвшөөрөгдсөний дараа нийтэд харагдана.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
