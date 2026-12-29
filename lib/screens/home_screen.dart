import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'commands_screen.dart';
import 'create_story_screen.dart';
import 'projects_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  void _soon(String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$name: بنبنيهو في المرحلة الجاية')),
    );
  }

  Future<void> _newStory() async {
    final project = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateStoryScreen()),
    );
    if (!mounted || project == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProjectsScreen()),
    );
  }

  void _openProjects() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProjectsScreen()),
    );
  }

  void _openCommands() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CommandsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _header(),
            const SizedBox(height: 16),
            _hero(),
            const SizedBox(height: 16),
            _commandsCard(),
            const SizedBox(height: 24),
            _sectionTitle('الشخصيات', 'مكتبة الشخصيات'),
            const SizedBox(height: 12),
            _row(const [
              ('رجل', Icons.man),
              ('سيدة', Icons.woman),
              ('شاب', Icons.face),
              ('بنت', Icons.face_3),
              ('طفل', Icons.child_care),
              ('كبير سن', Icons.elderly),
            ]),
            const SizedBox(height: 24),
            _sectionTitle('المشاهد', 'مكتبة المشاهد'),
            const SizedBox(height: 12),
            _row(const [
              ('حوش', Icons.home),
              ('دكان', Icons.storefront),
              ('سوق', Icons.shopping_bag),
              ('نيل', Icons.water),
              ('مكتب', Icons.business),
              ('مدرسة', Icons.school),
            ]),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primaryDark,
        onDestinationSelected: (i) {
          if (i == 1 || i == 2) {
            _openProjects();
          } else if (i != 0) {
            _soon('المزيد');
          }
          setState(() => _tab = 0);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.folder), label: 'مشاريعي'),
          NavigationDestination(icon: Icon(Icons.movie), label: 'الاستديو'),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: 'المزيد'),
        ],
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        const CircleAvatar(
          radius: 22,
          backgroundColor: AppColors.primaryDark,
          child: Icon(Icons.auto_stories, color: AppColors.gold),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('حكواتي',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Text('صورتك... حكايتك',
                  style: TextStyle(color: AppColors.textSecondary)),
            ],
          ),
        ),
        IconButton(
          onPressed: () => _soon('الإعدادات'),
          icon: const Icon(Icons.settings),
        ),
      ],
    );
  }

  Widget _hero() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.surfaceLight],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('اصنع قصتك من تلفونك',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            'اختار شخصياتك ومشهدك، واكتب الحكاية بالعربي، وخلي حكواتي يحركها ليك.',
            style: TextStyle(color: AppColors.textSecondary, height: 1.6),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _newStory,
              icon: const Icon(Icons.play_arrow),
              label: const Text('ابدأ قصة جديدة'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _commandsCard() {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: const CircleAvatar(
          backgroundColor: AppColors.primaryDark,
          child: Icon(Icons.auto_awesome, color: AppColors.gold),
        ),
        title: const Text('استديو الأوامر الذكية',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        subtitle: const Text('اكتب: امشي للزير واشرب موية، وهو يرتب الحركات'),
        trailing: const Icon(Icons.arrow_back_ios, size: 18),
        onTap: _openCommands,
      ),
    );
  }

  Widget _sectionTitle(String title, String action) {
    return Row(
      children: [
        Expanded(
          child: Text(title,
              style:
                  const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        ),
        TextButton(onPressed: () => _soon(action), child: const Text('عرض الكل')),
      ],
    );
  }

  Widget _row(List<(String, IconData)> items) {
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final (label, icon) = items[i];
          return InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: _newStory,
            child: Container(
              width: 92,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 36, color: AppColors.gold),
                  const SizedBox(height: 8),
                  Text(label),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
