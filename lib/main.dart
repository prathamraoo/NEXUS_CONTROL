import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NexusApp());
}

const Color bg = Color(0xFF090D16);
const Color panel = Color(0xFF121A29);
const Color panel2 = Color(0xFF192438);
const Color accent = Color(0xFF39D5C8);
const Color muted = Color(0xFF8997AC);

class NexusApp extends StatefulWidget {
  const NexusApp({super.key});

  @override
  State<NexusApp> createState() => _NexusAppState();
}

class _NexusAppState extends State<NexusApp> {
  final ImagePicker picker = ImagePicker();

  int page = 0;
  bool loading = true;
  bool connected = false;

  String name = 'Pratham Rao';
  String branch = 'Robotics & AI Engineering';
  String role = 'ENGINEER';

  String themeName = 'Cyber Green';
  double volume = 70;
  double brightness = 85;

  bool sound = true;
  bool notifications = true;

  Uint8List? avatar;

  final List<Color> themeColors = [
    const Color(0xFF39D5C8),
    const Color(0xFF6C8CFF),
    const Color(0xFFB879FF),
    const Color(0xFFFFA45C),
    const Color(0xFFFF668A),
  ];

  Color get themeColor {
    switch (themeName) {
      case 'Electric Blue':
        return const Color(0xFF6C8CFF);
      case 'Purple':
        return const Color(0xFFB879FF);
      case 'Sunset':
        return const Color(0xFFFFA45C);
      case 'Neon Pink':
        return const Color(0xFFFF668A);
      default:
        return accent;
    }
  }

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      name = prefs.getString('name') ?? name;
      branch = prefs.getString('branch') ?? branch;
      role = prefs.getString('role') ?? role;
      themeName = prefs.getString('theme') ?? themeName;
      volume = prefs.getDouble('volume') ?? volume;
      brightness = prefs.getDouble('brightness') ?? brightness;
      sound = prefs.getBool('sound') ?? sound;
      notifications = prefs.getBool('notifications') ?? notifications;

      final savedAvatar = prefs.getString('avatar');
      if (savedAvatar != null) {
        try {
          avatar = base64Decode(savedAvatar);
        } catch (_) {
          avatar = null;
        }
      }

      loading = false;
    });
  }

  Future<void> saveSettings() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('name', name);
    await prefs.setString('branch', branch);
    await prefs.setString('role', role);
    await prefs.setString('theme', themeName);
    await prefs.setDouble('volume', volume);
    await prefs.setDouble('brightness', brightness);
    await prefs.setBool('sound', sound);
    await prefs.setBool('notifications', notifications);

    if (avatar != null) {
      await prefs.setString('avatar', base64Encode(avatar!));
    } else {
      await prefs.remove('avatar');
    }
  }

  Future<void> update(VoidCallback action) async {
    setState(action);
    await saveSettings();
  }

  Future<void> pickPhoto() async {
    try {
      final XFile? file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );

      if (file == null) return;

      final bytes = await file.readAsBytes();

      if (bytes.length > 700000) {
        showMessage('Image is too large. Choose a smaller image.');
        return;
      }

      await update(() {
        avatar = bytes;
      });
    } catch (e) {
      showMessage('Could not load image: $e');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: panel2));
  }

  void navigate(int index) {
    setState(() => page = index);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NEXUS CONTROL',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.dark(primary: themeColor, surface: panel),
        fontFamily: 'Arial',
        sliderTheme: SliderThemeData(
          activeTrackColor: themeColor,
          thumbColor: themeColor,
          inactiveTrackColor: panel2,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: panel2,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: loading
          ? const LoadingScreen()
          : LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 760;

                return Scaffold(
                  body: SafeArea(
                    child: Row(
                      children: [
                        if (wide) buildSidebar(),
                        Expanded(
                          child: Column(
                            children: [
                              buildTopBar(),
                              Expanded(
                                child: IndexedStack(
                                  index: page,
                                  children: [
                                    dashboardPage(),
                                    profilePage(),
                                    studioPage(),
                                    audioPage(),
                                    settingsPage(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  bottomNavigationBar: wide ? null : buildBottomNav(),
                );
              },
            ),
    );
  }

  Widget buildSidebar() {
    final items = [
      ('Overview', Icons.grid_view_rounded),
      ('Identity', Icons.badge_outlined),
      ('Display Studio', Icons.palette_outlined),
      ('Audio', Icons.graphic_eq_rounded),
      ('Settings', Icons.settings_outlined),
    ];

    return Container(
      width: 225,
      color: const Color(0xFF0D1421),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          logo(),
          const SizedBox(height: 45),
          const Text(
            'WORKSPACE',
            style: TextStyle(
              color: muted,
              fontSize: 10,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(items.length, (i) {
            final selected = page == i;

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => navigate(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? themeColor.withOpacity(0.13)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: selected
                        ? Border.all(color: themeColor.withOpacity(0.3))
                        : null,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        items[i].$2,
                        color: selected ? themeColor : muted,
                        size: 19,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          items[i].$1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: selected ? Colors.white : muted,
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
          deviceMiniCard(),
        ],
      ),
    );
  }

  Widget buildBottomNav() {
    return NavigationBar(
      backgroundColor: const Color(0xFF0D1421),
      indicatorColor: themeColor.withOpacity(0.16),
      selectedIndex: page,
      onDestinationSelected: navigate,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.grid_view_rounded),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.badge_outlined),
          label: 'Profile',
        ),
        NavigationDestination(
          icon: Icon(Icons.palette_outlined),
          label: 'Studio',
        ),
        NavigationDestination(
          icon: Icon(Icons.graphic_eq_rounded),
          label: 'Audio',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          label: 'Settings',
        ),
      ],
    );
  }

  Widget buildTopBar() {
    final titles = [
      'Overview',
      'Engineer Identity',
      'Display Studio',
      'Audio Control',
      'Settings',
    ];

    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF202A3A))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titles[page],
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'NEXUS / SMART ENGINEER SYSTEM',
                  style: TextStyle(
                    fontSize: 9,
                    color: muted,
                    letterSpacing: 1.4,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.circle,
            size: 9,
            color: connected ? themeColor : Colors.orangeAccent,
          ),
          const SizedBox(width: 7),
          Text(
            connected ? 'CONNECTED' : 'DEMO MODE',
            style: const TextStyle(
              fontSize: 10,
              color: muted,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(width: 15),
          avatarWidget(35),
        ],
      ),
    );
  }

  Widget logo() {
    return Row(
      children: [
        Container(
          width: 39,
          height: 39,
          decoration: BoxDecoration(
            color: themeColor.withOpacity(0.13),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: themeColor.withOpacity(0.5)),
          ),
          child: Icon(Icons.memory_rounded, color: themeColor),
        ),
        const SizedBox(width: 10),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'NEXUS',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
            Text(
              'CONTROL',
              style: TextStyle(fontSize: 8, color: muted, letterSpacing: 3),
            ),
          ],
        ),
      ],
    );
  }

  Widget deviceMiniCard() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFF25334A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YOUR DEVICE',
            style: TextStyle(fontSize: 9, color: muted, letterSpacing: 1.5),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.memory, color: themeColor),
              const SizedBox(width: 9),
              const Expanded(
                child: Text('NEXUS BADGE', style: TextStyle(fontSize: 10)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            connected ? 'Connected' : 'Not paired yet',
            style: TextStyle(
              fontSize: 10,
              color: connected ? themeColor : Colors.orangeAccent,
            ),
          ),
        ],
      ),
    );
  }

  Widget dashboardPage() {
    final trimmedName = name.trim();
    final firstName = trimmedName.isEmpty
        ? 'there'
        : trimmedName.split(RegExp(r'\s+')).first;

    return content(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NEXUS / CONTROL ROOM',
                    style: TextStyle(
                      color: themeColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Good to see you, $firstName.',
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Your badge, tuned to you.',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            avatarWidget(48),
          ],
        ),
        const SizedBox(height: 24),
        deviceHero(),
        const SizedBox(height: 26),
        sectionTitle('YOUR SETUP', 'Current badge preferences'),
        const SizedBox(height: 13),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 560 ? 3 : 2;
            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.65,
              children: [
                statCard(
                  'Brightness',
                  '${brightness.round()}%',
                  Icons.brightness_6_outlined,
                ),
                statCard(
                  'Volume',
                  '${volume.round()}%',
                  Icons.volume_up_outlined,
                ),
                statCard('Theme', themeName, Icons.palette_outlined),
              ],
            );
          },
        ),
        const SizedBox(height: 26),
        sectionTitle('GO DIRECT', 'Jump to a control'),
        const SizedBox(height: 13),
        Row(
          children: [
            Expanded(
              child: quickButton(
                'Identity',
                Icons.person_outline,
                () => navigate(1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: quickButton(
                'Display',
                Icons.palette_outlined,
                () => navigate(2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: quickButton('Audio', Icons.graphic_eq, () => navigate(3)),
            ),
          ],
        ),
        const SizedBox(height: 20),
        infoCard(
          Icons.info_outline,
          'Prototype status',
          'Your profile and preferences work now. Bluetooth control is planned for a future ESP32-S3 badge integration.',
        ),
      ],
    );
  }

  Widget deviceHero() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 620;
        final intro = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'YOUR WORK.\nYOUR IDENTITY.',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w900,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Shape the profile and display of your NEXUS Smart Badge.',
              style: TextStyle(color: muted, fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: () => navigate(1),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('EDIT IDENTITY'),
                  style: FilledButton.styleFrom(
                    backgroundColor: themeColor,
                    foregroundColor: bg,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => showMessage(
                    'Bluetooth pairing is not available in this prototype.',
                  ),
                  icon: const Icon(Icons.bluetooth_searching, size: 16),
                  label: const Text('PAIR BADGE'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: themeColor,
                    side: BorderSide(color: themeColor.withValues(alpha: 0.55)),
                  ),
                ),
              ],
            ),
          ],
        );

        final preview = Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF080D14),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: themeColor.withValues(alpha: 0.45)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.memory_rounded, color: themeColor, size: 16),
                  const SizedBox(width: 7),
                  const Text(
                    'NEXUS',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.8,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    connected ? Icons.bluetooth_connected : Icons.bluetooth,
                    color: connected ? themeColor : muted,
                    size: 15,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              avatarWidget(58),
              const SizedBox(height: 11),
              Text(
                name.trim().isEmpty ? 'YOUR NAME' : name.trim().toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: themeColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                role.trim().isEmpty ? 'ENGINEER' : role.trim().toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: muted, fontSize: 9),
              ),
              const SizedBox(height: 17),
              Container(
                height: 3,
                width: 70,
                decoration: BoxDecoration(
                  color: themeColor,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
        );

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              colors: [
                themeColor.withValues(alpha: 0.2),
                const Color(0xFF17243A),
                panel,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: themeColor.withValues(alpha: 0.32)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.memory_rounded, color: themeColor, size: 22),
                  const SizedBox(width: 9),
                  const Expanded(
                    child: Text(
                      'NEXUS SMART BADGE',
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.3,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  badge(connected ? 'CONNECTED' : 'DEMO BUILD'),
                ],
              ),
              const SizedBox(height: 24),
              if (compact) ...[
                intro,
                const SizedBox(height: 22),
                SizedBox(width: double.infinity, child: preview),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: intro),
                    const SizedBox(width: 28),
                    SizedBox(width: 220, child: preview),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget profilePage() {
    final nameController = TextEditingController(text: name);
    final branchController = TextEditingController(text: branch);
    final roleController = TextEditingController(text: role);

    return content(
      children: [
        sectionTitle('ENGINEER IDENTITY', 'Your digital badge profile'),
        const SizedBox(height: 20),
        Center(
          child: Column(
            children: [
              avatarWidget(110),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: pickPhoto,
                icon: const Icon(Icons.add_a_photo_outlined, size: 16),
                label: const Text('CHANGE PROFILE PHOTO'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        fieldLabel('FULL NAME'),
        TextField(
          controller: nameController,
          onChanged: (v) => update(() => name = v),
          decoration: const InputDecoration(
            hintText: 'Enter your name',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 18),
        fieldLabel('BRANCH / SPECIALISATION'),
        TextField(
          controller: branchController,
          onChanged: (v) => update(() => branch = v),
          decoration: const InputDecoration(
            hintText: 'Your engineering branch',
            prefixIcon: Icon(Icons.school_outlined),
          ),
        ),
        const SizedBox(height: 18),
        fieldLabel('BADGE DESIGNATION'),
        TextField(
          controller: roleController,
          onChanged: (v) => update(() => role = v),
          decoration: const InputDecoration(
            hintText: 'Your designation',
            prefixIcon: Icon(Icons.work_outline),
          ),
        ),
        const SizedBox(height: 25),
        sectionTitle('BADGE PREVIEW', 'Live identity preview'),
        const SizedBox(height: 12),
        identityPreview(),
        const SizedBox(height: 15),
        infoCard(
          Icons.cloud_done_outlined,
          'Auto-save enabled',
          'Your profile details are saved locally in this browser.',
        ),
      ],
    );
  }

  Widget identityPreview() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: themeColor.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          avatarWidget(75),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? 'ENGINEER NAME' : name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  branch,
                  style: const TextStyle(color: muted, fontSize: 11),
                ),
                const SizedBox(height: 9),
                badge(role.toUpperCase()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget studioPage() {
    final themes = [
      'Cyber Green',
      'Electric Blue',
      'Purple',
      'Sunset',
      'Neon Pink',
    ];

    return content(
      children: [
        sectionTitle('DISPLAY STUDIO', 'Customise your badge appearance'),
        const SizedBox(height: 20),
        displayPreview(),
        const SizedBox(height: 28),
        sectionTitle('COLOUR THEMES', 'Choose your interface accent'),
        const SizedBox(height: 14),
        ...themes.map((theme) {
          final selected = themeName == theme;
          final color = theme == 'Cyber Green'
              ? const Color(0xFF39D5C8)
              : theme == 'Electric Blue'
              ? const Color(0xFF6C8CFF)
              : theme == 'Purple'
              ? const Color(0xFFB879FF)
              : theme == 'Sunset'
              ? const Color(0xFFFFA45C)
              : const Color(0xFFFF668A);

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () => update(() => themeName = theme),
              borderRadius: BorderRadius.circular(13),
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: selected ? color.withOpacity(0.12) : panel,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: selected ? color : const Color(0xFF25334A),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(radius: 10, backgroundColor: color),
                    const SizedBox(width: 13),
                    Expanded(child: Text(theme)),
                    if (selected) Icon(Icons.check_circle, color: color),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 20),
        sectionTitle('SCREEN BRIGHTNESS', 'Display preference'),
        Slider(
          value: brightness,
          min: 0,
          max: 100,
          onChanged: (v) => update(() => brightness = v),
        ),
        Text('${brightness.round()}%', style: TextStyle(color: themeColor)),
        infoCard(
          Icons.lightbulb_outline,
          'Display settings',
          'These preferences are saved in the app. Actual badge brightness control requires the ESP32 connection.',
        ),
      ],
    );
  }

  Widget displayPreview() {
    return Center(
      child: Container(
        width: 270,
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: const Color(0xFF030609),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: themeColor.withOpacity(0.7), width: 2),
          boxShadow: [
            BoxShadow(color: themeColor.withOpacity(0.12), blurRadius: 25),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.memory, color: themeColor, size: 17),
                const SizedBox(width: 7),
                const Text(
                  'NEXUS',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Icon(Icons.bluetooth, color: muted, size: 15),
              ],
            ),
            const SizedBox(height: 22),
            avatarWidget(75),
            const SizedBox(height: 13),
            Text(
              name.toUpperCase(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: themeColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              role.toUpperCase(),
              style: const TextStyle(color: muted, fontSize: 9),
            ),
            const SizedBox(height: 20),
            Container(
              height: 4,
              width: 90,
              decoration: BoxDecoration(
                color: themeColor,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget audioPage() {
    return content(
      children: [
        sectionTitle('AUDIO CONTROL', 'Sound configuration'),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF25334A)),
          ),
          child: Column(
            children: [
              Icon(Icons.graphic_eq, color: themeColor, size: 65),
              const SizedBox(height: 14),
              const Text(
                'NEXUS AUDIO SYSTEM',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Configure your badge sound experience',
                style: TextStyle(color: muted, fontSize: 11),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  const Icon(Icons.volume_down, color: muted),
                  Expanded(
                    child: Slider(
                      value: volume,
                      min: 0,
                      max: 100,
                      onChanged: (v) => update(() => volume = v),
                    ),
                  ),
                  const Icon(Icons.volume_up, color: muted),
                ],
              ),
              Text(
                '${volume.round()}%',
                style: TextStyle(
                  color: themeColor,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        sectionTitle('SOUND PREFERENCES', 'Manage audio behaviour'),
        const SizedBox(height: 12),
        settingTile(
          Icons.notifications_active_outlined,
          'Sound effects',
          'Enable badge sound effects',
          sound,
          (v) => update(() => sound = v),
        ),
        settingTile(
          Icons.notifications_outlined,
          'Notifications',
          'Enable notification preferences',
          notifications,
          (v) => update(() => notifications = v),
        ),
        const SizedBox(height: 15),
        infoCard(
          Icons.speaker_outlined,
          'Hardware audio',
          'Volume and sound settings are currently stored in the app. The physical speaker will be tested after the amplifier and ESP32 are connected.',
        ),
      ],
    );
  }

  Widget settingsPage() {
    return content(
      children: [
        sectionTitle('APPLICATION SETTINGS', 'NEXUS CONTROL'),
        const SizedBox(height: 18),
        settingTile(
          Icons.bluetooth,
          'Demo connection',
          'Simulate badge connection status',
          connected,
          (v) => setState(() => connected = v),
        ),
        const SizedBox(height: 15),
        infoCard(
          Icons.storage_outlined,
          'Local storage',
          'Profile and preferences are saved using SharedPreferences.',
        ),
        const SizedBox(height: 15),
        infoCard(
          Icons.developer_board_outlined,
          'Hardware',
          'Controller: ESP32-S3 (planned). Bluetooth Low Energy integration will be added and tested with the actual board.',
        ),
        const SizedBox(height: 15),
        infoCard(
          Icons.phone_iphone_outlined,
          'Platform',
          'Flutter app designed for Android, iOS and web. iOS installation and final testing require a Mac with Xcode.',
        ),
        const SizedBox(height: 25),
        sectionTitle('ABOUT', 'Project information'),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'NEXUS CONTROL',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  letterSpacing: 1.5,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Version 1.0.0 Prototype',
                style: TextStyle(color: muted, fontSize: 11),
              ),
              SizedBox(height: 15),
              Text(
                'A companion application for the NEXUS Smart Engineer Badge project.',
                style: TextStyle(color: muted, fontSize: 12, height: 1.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: panel,
                  title: const Text('Reset settings?'),
                  content: const Text(
                    'This will erase your saved profile and preferences.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('CANCEL'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('RESET'),
                    ),
                  ],
                ),
              );

              if (confirmed == true) {
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                if (!mounted) return;
                setState(() {
                  name = 'Pratham Rao';
                  branch = 'Robotics & AI Engineering';
                  role = 'ENGINEER';
                  themeName = 'Cyber Green';
                  volume = 70;
                  brightness = 85;
                  sound = true;
                  notifications = true;
                  avatar = null;
                  connected = false;
                });
                showMessage('Settings reset.');
              }
            },
            icon: const Icon(Icons.restart_alt),
            label: const Text('RESET APPLICATION SETTINGS'),
          ),
        ),
      ],
    );
  }

  Widget content({required List<Widget> children}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );
  }

  Widget avatarWidget(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: panel2,
        border: Border.all(color: themeColor, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: avatar != null
          ? Image.memory(avatar!, fit: BoxFit.cover)
          : Icon(Icons.person, size: size * 0.55, color: themeColor),
    );
  }

  Widget sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 5),
        Text(subtitle, style: const TextStyle(color: muted, fontSize: 11)),
      ],
    );
  }

  Widget fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: muted,
          fontSize: 10,
          letterSpacing: 1.2,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget badge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: themeColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: themeColor.withOpacity(0.4)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: themeColor,
          fontSize: 9,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFF25334A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: themeColor, size: 20),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          Text(title, style: const TextStyle(color: muted, fontSize: 10)),
        ],
      ),
    );
  }

  Widget quickButton(String title, IconData icon, VoidCallback action) {
    return InkWell(
      onTap: action,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 8),
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0xFF25334A)),
        ),
        child: Column(
          children: [
            Icon(icon, color: themeColor),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget infoCard(IconData icon, String title, String description) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF25334A)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: themeColor, size: 21),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget settingTile(
    IconData icon,
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFF25334A)),
      ),
      child: Row(
        children: [
          Icon(icon, color: themeColor, size: 21),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: muted, fontSize: 10),
                ),
              ],
            ),
          ),
          Switch(value: value, activeColor: themeColor, onChanged: onChanged),
        ],
      ),
    );
  }
}

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: bg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.memory_rounded, color: accent, size: 55),
            SizedBox(height: 15),
            Text(
              'NEXUS CONTROL',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                letterSpacing: 3,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),
            CircularProgressIndicator(color: accent),
          ],
        ),
      ),
    );
  }
}
