import 'package:flutter/material.dart';

void main() {
  runApp(const NawaawiApp());
}

const _navy = Color(0xFF142D4E);
const _teal = Color(0xFF168C87);
const _canvas = Color(0xFFF4F7FA);
const _logoUrl =
    'https://scontent.fbsa2-1.fna.fbcdn.net/v/t39.30808-1/675961138_1585895030203099_9163739213904672783_n.jpg?stp=dst-jpg_tt6&cstp=mx1254x1254&ctp=s200x200&_nc_cat=108&_nc_map=urlgen_bucketless&ccb=1-7&_nc_sid=2d3e12&_nc_ohc=DGGbAewJYQQQ7kNvwGulPZn&_nc_oc=AdpLT-jG7IFNJrI_UrDY4EECiNashIRrsQMMFOmOKllIL49lqbfLoCMzIU1VJ2ssHFY&_nc_zt=24&_nc_ht=scontent.fbsa2-1.fna&_nc_gid=GrZurT-3A-9UgCox93j3cg&_nc_ss=7a389&oh=00_AQWqMROEcOyXZP77yzILvts0y-zDdBC6m6Imo8Wz1yzM4A&oe=6B15B18E';

class NawaawiApp extends StatelessWidget {
  const NawaawiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nawaawi School Portal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _teal,
          primary: _navy,
          surface: Colors.white,
        ),
        fontFamily: 'Roboto',
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF7F9FB),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE5EAF0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE5EAF0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _teal, width: 1.5),
          ),
        ),
      ),
      home: const PortalGate(),
    );
  }
}

enum PortalRole { administrator, student }

enum PortalSection {
  overview,
  students,
  exams,
  attendance,
  schedule,
  announcements,
}

class PortalGate extends StatefulWidget {
  const PortalGate({super.key});

  @override
  State<PortalGate> createState() => _PortalGateState();
}

class _PortalGateState extends State<PortalGate> {
  PortalRole? _role;
  String _name = '';

  void _signIn(PortalRole role, String name) {
    setState(() {
      _role = role;
      _name = name.isEmpty
          ? (role == PortalRole.student ? 'Amina Yusuf' : 'School Admin')
          : name;
    });
  }

  void _signOut() {
    setState(() {
      _role = null;
      _name = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_role == null) {
      return LoginPage(onSignIn: _signIn);
    }
    return SchoolDashboard(role: _role!, name: _name, onSignOut: _signOut);
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({required this.onSignIn, super.key});

  final void Function(PortalRole role, String name) onSignIn;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  PortalRole _role = PortalRole.administrator;
  bool _isSignUp = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final username = _usernameController.text.trim();
    final name = _isSignUp && _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : username
              .split(RegExp(r'[_\s.-]+'))
              .where((part) => part.isNotEmpty)
              .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
              .join(' ');
    widget.onSignIn(_isSignUp ? PortalRole.student : _role, name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 850;
          return Row(
            children: [
              if (wide) const Expanded(flex: 11, child: _WelcomePanel()),
              Expanded(
                flex: wide ? 9 : 1,
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: wide ? 56 : 28,
                      vertical: 32,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 430),
                      child: _buildForm(context),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (MediaQuery.sizeOf(context).width < 850) ...[
          const _BrandLockup(),
          const SizedBox(height: 44),
        ],
        Text(
          _isSignUp ? 'Create your account' : 'Welcome back',
          style: const TextStyle(
            color: _navy,
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _isSignUp
              ? 'Join the Nawaawi School community.'
              : 'Sign in to continue to your school portal.',
          style: const TextStyle(color: Color(0xFF748194), fontSize: 15),
        ),
        const SizedBox(height: 28),
        if (!_isSignUp) ...[
          const Text(
            'Sign in as',
            style: TextStyle(fontWeight: FontWeight.w600, color: _navy),
          ),
          const SizedBox(height: 9),
          _RoleSelector(
            role: _role,
            onChanged: (role) => setState(() => _role = role),
          ),
          const SizedBox(height: 22),
        ],
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isSignUp) ...[
                const _FieldLabel('Full name'),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Amina Yusuf',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter your full name'
                      : null,
                ),
                const SizedBox(height: 17),
              ],
              const _FieldLabel('Username'),
              TextFormField(
                controller: _usernameController,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                decoration: const InputDecoration(
                  hintText: 'Enter your username',
                  prefixIcon: Icon(Icons.alternate_email_rounded),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter your username'
                    : null,
              ),
              const SizedBox(height: 17),
              const _FieldLabel('Password'),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  hintText: 'Enter your password',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    tooltip: _obscurePassword
                        ? 'Show password'
                        : 'Hide password',
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (value) => value == null || value.isEmpty
                    ? 'Enter your password'
                    : null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: _navy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _isSignUp ? 'Create account' : 'Sign in',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 21),
        Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _isSignUp ? 'Already have an account? ' : 'New to Nawaawi? ',
                style: const TextStyle(color: Color(0xFF748194)),
              ),
              TextButton(
                onPressed: () => setState(() {
                  _isSignUp = !_isSignUp;
                  _role = PortalRole.student;
                }),
                child: Text(
                  _isSignUp ? 'Sign in' : 'Create an account',
                  style: const TextStyle(
                    color: _teal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        const Center(
          child: Text(
            'Demo portal · Your data stays on this device',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Color(0xFF9AA5B2)),
          ),
        ),
      ],
    );
  }
}

class _WelcomePanel extends StatelessWidget {
  const _WelcomePanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(14),
      padding: const EdgeInsets.all(44),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF17385C), Color(0xFF102746)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -25,
            top: 110,
            child: Icon(
              Icons.auto_stories_rounded,
              size: 300,
              color: Colors.white.withValues(alpha: 0.035),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _BrandLockup(inverse: true),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  'LEARN · GROW · EXCEL',
                  style: TextStyle(
                    letterSpacing: 1.4,
                    fontSize: 11,
                    color: Color(0xFFBDEBE5),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Your learning\njourney starts here.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  height: 1.15,
                  letterSpacing: -1.4,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'One place for students, teachers, and families to stay connected with school life.',
                style: TextStyle(
                  color: Color(0xFFCED8E5),
                  fontSize: 16,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 32),
              const _WelcomeFeature(
                icon: Icons.insights_rounded,
                text: 'Follow academic progress',
              ),
              const SizedBox(height: 15),
              const _WelcomeFeature(
                icon: Icons.event_available_rounded,
                text: 'Stay on top of attendance and schedules',
              ),
              const SizedBox(height: 15),
              const _WelcomeFeature(
                icon: Icons.campaign_outlined,
                text: 'Get the latest school updates',
              ),
              const Spacer(),
              const Text(
                'A brighter future begins with a great education.',
                style: TextStyle(color: Color(0xFFAAB9CC), fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BrandLockup extends StatelessWidget {
  const _BrandLockup({this.inverse = false});

  final bool inverse;

  @override
  Widget build(BuildContext context) {
    final textColor = inverse ? Colors.white : _navy;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Image.network(
              _logoUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: const Color(0xFFE2F2F1),
                alignment: Alignment.center,
                child: const Icon(Icons.school_rounded, color: _teal, size: 29),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nawaawi',
              style: TextStyle(
                color: textColor,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'SCHOOL PORTAL',
              style: TextStyle(
                color: inverse
                    ? const Color(0xFFB7C7D9)
                    : const Color(0xFF7F8B9B),
                fontSize: 9,
                letterSpacing: 1.3,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _WelcomeFeature extends StatelessWidget {
  const _WelcomeFeature({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF83D6CB)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text, style: const TextStyle(color: Color(0xFFE0E7EF))),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: _navy,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _RoleSelector extends StatelessWidget {
  const _RoleSelector({required this.role, required this.onChanged});

  final PortalRole role;
  final ValueChanged<PortalRole> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _RoleOption(
            title: 'Administrator',
            icon: Icons.admin_panel_settings_outlined,
            selected: role == PortalRole.administrator,
            onTap: () => onChanged(PortalRole.administrator),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _RoleOption(
            title: 'Student',
            icon: Icons.school_outlined,
            selected: role == PortalRole.student,
            onTap: () => onChanged(PortalRole.student),
          ),
        ),
      ],
    );
  }
}

class _RoleOption extends StatelessWidget {
  const _RoleOption({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFEAF4F3) : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? _teal : const Color(0xFFE5EAF0),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: selected ? _teal : Colors.blueGrey),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? _navy : const Color(0xFF68778A),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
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

class SchoolDashboard extends StatefulWidget {
  const SchoolDashboard({
    required this.role,
    required this.name,
    required this.onSignOut,
    super.key,
  });

  final PortalRole role;
  final String name;
  final VoidCallback onSignOut;

  @override
  State<SchoolDashboard> createState() => _SchoolDashboardState();
}

class _SchoolDashboardState extends State<SchoolDashboard> {
  PortalSection _section = PortalSection.overview;
  final List<_Student> _students = [
    _Student('Amina Yusuf', 'NW-2024-031', 'Grade 10', true),
    _Student('Omar Hassan', 'NW-2024-018', 'Grade 10', true),
    _Student('Fatima Ali', 'NW-2023-064', 'Grade 9', false),
    _Student('Mohamed Noor', 'NW-2024-027', 'Grade 10', true),
  ];
  final List<_ExamResult> _results = [
    _ExamResult('Mathematics', 'Midterm Examination', 'A', '92%', 'May 14'),
    _ExamResult(
      'English Language',
      'Writing Assessment',
      'A-',
      '88%',
      'May 12',
    ),
    _ExamResult('Biology', 'Unit 4 Quiz', 'B+', '84%', 'May 10'),
    _ExamResult('History', 'Chapter Assessment', 'A', '95%', 'May 08'),
  ];
  final List<_Announcement> _announcements = [
    const _Announcement(
      'SCHOOL EVENT',
      'Science fair registration is open',
      'Students in Grades 7–12 can register their projects with the Science Department by May 21.',
      'May 16, 2026',
      Icons.science_outlined,
      _teal,
    ),
    const _Announcement(
      'IMPORTANT',
      'Final examination schedule',
      'The term examination timetable is now available. Please check your class schedule for room details.',
      'May 14, 2026',
      Icons.assignment_outlined,
      Color(0xFFE19A44),
    ),
    const _Announcement(
      'SCHOOL NEWS',
      'Parent–teacher meeting',
      'Families are invited to meet with teachers on May 26. Please contact the school office to book a time.',
      'May 12, 2026',
      Icons.groups_outlined,
      Color(0xFF6875C5),
    ),
  ];

  bool get _isAdmin => widget.role == PortalRole.administrator;
  String get _roleLabel => _isAdmin ? 'Administrator' : 'Student';

  List<PortalSection> get _sections => _isAdmin
      ? PortalSection.values
      : const [
          PortalSection.overview,
          PortalSection.exams,
          PortalSection.attendance,
          PortalSection.schedule,
          PortalSection.announcements,
        ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 850;
        return Scaffold(
          body: Row(
            children: [
              if (wide) _buildSideNavigation(),
              Expanded(
                child: Column(
                  children: [
                    _buildTopBar(wide),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          wide ? 34 : 18,
                          28,
                          wide ? 34 : 18,
                          30,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1250),
                            child: _buildSectionContent(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: wide ? null : _buildBottomNavigation(),
        );
      },
    );
  }

  Widget _buildSideNavigation() {
    return Container(
      width: 245,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(18, 24, 14, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 7, bottom: 36),
            child: _BrandLockup(),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 10, bottom: 12),
            child: Text(
              'MAIN MENU',
              style: TextStyle(
                color: Color(0xFF9AA5B2),
                fontSize: 10,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ..._sections.map((section) => _navItem(section)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F7F7),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.help_outline_rounded, color: _teal, size: 20),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    _isAdmin ? 'School admin tools' : 'Need help?',
                    style: const TextStyle(
                      color: _navy,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: _teal,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItem(PortalSection section) {
    final selected = _section == section;
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: InkWell(
        onTap: () => setState(() => _section = section),
        borderRadius: BorderRadius.circular(11),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFEAF4F3) : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Row(
            children: [
              Icon(
                _sectionIcon(section),
                size: 19,
                color: selected ? _teal : const Color(0xFF8390A0),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _sectionTitle(section),
                  style: TextStyle(
                    color: selected ? _navy : const Color(0xFF667487),
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(bool wide) {
    return Container(
      height: 76,
      padding: EdgeInsets.symmetric(horizontal: wide ? 34 : 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEDF0F3))),
      ),
      child: Row(
        children: [
          if (!wide) ...[const _SmallLogo(), const SizedBox(width: 11)],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _sectionTitle(_section),
                  style: const TextStyle(
                    color: _navy,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                if (wide)
                  const Text(
                    'Nawaawi School · Academic year 2025–2026',
                    style: TextStyle(color: Color(0xFF8995A4), fontSize: 11),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => _showMessage('You are all caught up.'),
            icon: Badge(
              smallSize: 8,
              backgroundColor: const Color(0xFFE97867),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: Color(0xFF667487),
              ),
            ),
          ),
          const SizedBox(width: 4),
          CircleAvatar(
            radius: 17,
            backgroundColor: const Color(0xFFE5F1F0),
            child: Text(
              widget.name.isEmpty ? 'N' : widget.name[0].toUpperCase(),
              style: const TextStyle(
                color: _teal,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          if (wide) ...[
            const SizedBox(width: 9),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.name,
                  style: const TextStyle(
                    color: _navy,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                Text(
                  _roleLabel,
                  style: const TextStyle(
                    color: Color(0xFF8995A4),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
          ],
          PopupMenuButton<String>(
            tooltip: 'Account menu',
            onSelected: (value) {
              if (value == 'signout') widget.onSignOut();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'signout',
                child: Row(
                  children: [
                    Icon(Icons.logout_rounded, size: 18),
                    SizedBox(width: 10),
                    Text('Sign out'),
                  ],
                ),
              ),
            ],
            child: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Color(0xFF8995A4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    final items = _sections.take(5).toList();
    return NavigationBar(
      selectedIndex: items.indexOf(_section).clamp(0, items.length - 1),
      onDestinationSelected: (index) => setState(() => _section = items[index]),
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFFEAF4F3),
      height: 68,
      destinations: items
          .map(
            (section) => NavigationDestination(
              icon: Icon(_sectionIcon(section)),
              label: _sectionTitle(section),
            ),
          )
          .toList(),
    );
  }

  Widget _buildSectionContent() {
    switch (_section) {
      case PortalSection.overview:
        return _buildOverview();
      case PortalSection.students:
        return _buildStudents();
      case PortalSection.exams:
        return _buildExams();
      case PortalSection.attendance:
        return _buildAttendance();
      case PortalSection.schedule:
        return _buildSchedule();
      case PortalSection.announcements:
        return _buildAnnouncements();
    }
  }

  Widget _buildOverview() {
    final title = _isAdmin
        ? 'Good morning, ${widget.name.split(' ').first} 👋'
        : 'Welcome back, ${widget.name.split(' ').first} 👋';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _navy,
            fontWeight: FontWeight.w800,
            fontSize: 25,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _isAdmin
              ? 'Here’s what’s happening across your school today.'
              : 'Here’s your learning snapshot for today.',
          style: const TextStyle(color: Color(0xFF7C8998), fontSize: 14),
        ),
        const SizedBox(height: 24),
        if (_isAdmin) _buildAdminOverview() else _buildStudentOverview(),
      ],
    );
  }

  Widget _buildAdminOverview() {
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final count = constraints.maxWidth < 580 ? 2 : 4;
            final width = (constraints.maxWidth - (count - 1) * 14) / count;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                SizedBox(
                  width: width,
                  child: const _StatCard(
                    label: 'Total students',
                    value: '1,248',
                    detail: '+24 this term',
                    icon: Icons.groups_2_outlined,
                    tint: Color(0xFFEAF4F3),
                    color: _teal,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: const _StatCard(
                    label: 'Attendance today',
                    value: '94.8%',
                    detail: '1,183 present',
                    icon: Icons.fact_check_outlined,
                    tint: Color(0xFFEEF1FA),
                    color: Color(0xFF6875C5),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: const _StatCard(
                    label: 'Classes',
                    value: '36',
                    detail: 'Across 8 grades',
                    icon: Icons.menu_book_outlined,
                    tint: Color(0xFFFFF3E6),
                    color: Color(0xFFE19A44),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: const _StatCard(
                    label: 'Upcoming exams',
                    value: '08',
                    detail: 'Next: May 20',
                    icon: Icons.assignment_outlined,
                    tint: Color(0xFFFBEDEC),
                    color: Color(0xFFD4766B),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 760) {
              return Column(
                children: [
                  _buildAttendanceSummary(),
                  const SizedBox(height: 16),
                  _buildUpcomingCard(),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: _buildAttendanceSummary()),
                const SizedBox(width: 16),
                Expanded(flex: 5, child: _buildUpcomingCard()),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        _buildRecentActivity(),
      ],
    );
  }

  Widget _buildStudentOverview() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              colors: [Color(0xFF1D5472), Color(0xFF168C87)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your term is going great!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You’re making steady progress. Keep up the excellent work.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Icon(
                Icons.auto_graph_rounded,
                color: Color(0xFFB8F0E7),
                size: 42,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final count = constraints.maxWidth < 580 ? 2 : 4;
            final width = (constraints.maxWidth - (count - 1) * 14) / count;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                SizedBox(
                  width: width,
                  child: const _StatCard(
                    label: 'Average score',
                    value: '89.5%',
                    detail: 'Excellent work',
                    icon: Icons.trending_up_rounded,
                    tint: Color(0xFFEAF4F3),
                    color: _teal,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: const _StatCard(
                    label: 'Attendance',
                    value: '96%',
                    detail: '2 days absent',
                    icon: Icons.fact_check_outlined,
                    tint: Color(0xFFEEF1FA),
                    color: Color(0xFF6875C5),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: const _StatCard(
                    label: 'Class rank',
                    value: '04',
                    detail: 'Out of 32 students',
                    icon: Icons.emoji_events_outlined,
                    tint: Color(0xFFFFF3E6),
                    color: Color(0xFFE19A44),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: const _StatCard(
                    label: 'Upcoming exams',
                    value: '02',
                    detail: 'Next: Mathematics',
                    icon: Icons.assignment_outlined,
                    tint: Color(0xFFFBEDEC),
                    color: Color(0xFFD4766B),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final results = _buildRecentResults();
            final schedule = _buildStudentSchedule();
            if (constraints.maxWidth < 760) {
              return Column(
                children: [results, const SizedBox(height: 16), schedule],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: results),
                const SizedBox(width: 16),
                Expanded(flex: 5, child: schedule),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildAttendanceSummary() {
    return _Panel(
      title: 'Attendance overview',
      subtitle: 'School-wide attendance this week',
      trailing: TextButton(
        onPressed: () => setState(() => _section = PortalSection.attendance),
        child: const Text('View details'),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(
                width: 104,
                height: 104,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 92,
                      height: 92,
                      child: CircularProgressIndicator(
                        value: 0.948,
                        strokeWidth: 10,
                        backgroundColor: Color(0xFFE9F0F1),
                        valueColor: AlwaysStoppedAnimation<Color>(_teal),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '94.8%',
                          style: TextStyle(
                            color: _navy,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          'present',
                          style: TextStyle(
                            color: Color(0xFF8A96A4),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LegendRow(color: _teal, label: 'Present', value: '1,183'),
                    SizedBox(height: 12),
                    _LegendRow(
                      color: Color(0xFFE4A04B),
                      label: 'Absent',
                      value: '46',
                    ),
                    SizedBox(height: 12),
                    _LegendRow(
                      color: Color(0xFFDCE3EB),
                      label: 'Late',
                      value: '19',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 21),
          const Divider(height: 1, color: Color(0xFFEDF0F3)),
          const SizedBox(height: 15),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: Color(0xFF8995A4),
              ),
              const SizedBox(width: 8),
              const Text(
                'Monday, May 18',
                style: TextStyle(
                  color: Color(0xFF697789),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4F3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '+2.4% this week',
                  style: TextStyle(
                    color: _teal,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingCard() {
    return _Panel(
      title: 'Upcoming events',
      subtitle: 'Mark your calendar',
      trailing: TextButton(
        onPressed: () => setState(() => _section = PortalSection.schedule),
        child: const Text('See all'),
      ),
      child: const Column(
        children: [
          _EventRow(
            day: '20',
            month: 'MAY',
            title: 'Mathematics final exam',
            subtitle: 'Grade 10 · 9:00 AM',
            color: Color(0xFFD4766B),
          ),
          Divider(height: 23, color: Color(0xFFEDF0F3)),
          _EventRow(
            day: '22',
            month: 'MAY',
            title: 'Science fair',
            subtitle: 'Main hall · 10:30 AM',
            color: _teal,
          ),
          Divider(height: 23, color: Color(0xFFEDF0F3)),
          _EventRow(
            day: '26',
            month: 'MAY',
            title: 'Parent–teacher meeting',
            subtitle: 'All grades · 2:00 PM',
            color: Color(0xFF6875C5),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity() {
    return _Panel(
      title: 'Recent activity',
      subtitle: 'Latest updates from across the school',
      child: const Column(
        children: [
          _ActivityRow(
            icon: Icons.assignment_turned_in_outlined,
            title: 'Exam results entered',
            subtitle: 'Mathematics · Grade 10',
            time: '10 min ago',
            color: _teal,
          ),
          Divider(height: 20, color: Color(0xFFEDF0F3)),
          _ActivityRow(
            icon: Icons.campaign_outlined,
            title: 'New announcement published',
            subtitle: 'Science fair registration is open',
            time: '1 hour ago',
            color: Color(0xFFE19A44),
          ),
          Divider(height: 20, color: Color(0xFFEDF0F3)),
          _ActivityRow(
            icon: Icons.how_to_reg_outlined,
            title: 'Attendance marked',
            subtitle: 'Grade 9 · Morning session',
            time: '2 hours ago',
            color: Color(0xFF6875C5),
          ),
        ],
      ),
    );
  }

  Widget _buildStudents() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(
          title: 'Students',
          subtitle: 'Manage student records and enrollment.',
          action: FilledButton.icon(
            onPressed: _showAddStudentDialog,
            icon: const Icon(Icons.add_rounded, size: 19),
            label: const Text('Add student'),
            style: FilledButton.styleFrom(
              backgroundColor: _navy,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 20),
        _Panel(
          title: 'Student directory',
          subtitle: '${_students.length} student records',
          child: Column(
            children: [
              for (var i = 0; i < _students.length; i++) ...[
                _StudentRow(
                  student: _students[i],
                  onTap: () => _showStudentDetails(_students[i]),
                ),
                if (i < _students.length - 1)
                  const Divider(height: 1, color: Color(0xFFEDF0F3)),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExams() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(
          title: 'Exam results',
          subtitle: _isAdmin
              ? 'Review and enter student assessment results.'
              : 'Your latest assessments and grades.',
          action: _isAdmin
              ? FilledButton.icon(
                  onPressed: _showAddResultDialog,
                  icon: const Icon(Icons.add_rounded, size: 19),
                  label: const Text('Enter result'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _navy,
                    foregroundColor: Colors.white,
                  ),
                )
              : null,
        ),
        const SizedBox(height: 20),
        _isAdmin
            ? _Panel(
                title: 'Latest results',
                subtitle: '${_results.length} assessment records',
                child: Column(
                  children: [
                    for (var i = 0; i < _results.length; i++) ...[
                      _ResultRow(result: _results[i]),
                      if (i < _results.length - 1)
                        const Divider(height: 1, color: Color(0xFFEDF0F3)),
                    ],
                  ],
                ),
              )
            : _buildRecentResults(),
      ],
    );
  }

  Widget _buildRecentResults() {
    return _Panel(
      title: 'Recent exam results',
      subtitle: 'Your latest assessments',
      trailing: TextButton(
        onPressed: () => setState(() => _section = PortalSection.exams),
        child: const Text('All results'),
      ),
      child: Column(
        children: [
          for (var i = 0; i < _results.length; i++) ...[
            _ResultRow(result: _results[i]),
            if (i < _results.length - 1)
              const Divider(height: 1, color: Color(0xFFEDF0F3)),
          ],
        ],
      ),
    );
  }

  Widget _buildAttendance() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(
          title: 'Attendance',
          subtitle: _isAdmin
              ? 'Track and update daily student attendance.'
              : 'Your attendance record for this term.',
          action: _isAdmin
              ? OutlinedButton.icon(
                  onPressed: () =>
                      _showMessage('Attendance sheet is up to date.'),
                  icon: const Icon(Icons.download_outlined, size: 18),
                  label: const Text('Export report'),
                )
              : null,
        ),
        const SizedBox(height: 20),
        if (!_isAdmin)
          const _StatCard(
            label: 'Your attendance rate',
            value: '96%',
            detail: 'Present 48 · Absent 2 · Late 1',
            icon: Icons.fact_check_outlined,
            tint: Color(0xFFEAF4F3),
            color: _teal,
          ),
        if (!_isAdmin) const SizedBox(height: 16),
        _Panel(
          title: _isAdmin ? 'Today · Grade 10' : 'Recent attendance',
          subtitle: _isAdmin
              ? 'Tap a status to update today’s register.'
              : 'Your attendance for the last school days.',
          child: Column(
            children: [
              for (var i = 0; i < _students.length; i++) ...[
                if (_isAdmin)
                  _AttendanceAdminRow(
                    student: _students[i],
                    onToggle: () => setState(
                      () => _students[i].present = !_students[i].present,
                    ),
                  )
                else
                  _AttendanceStudentRow(
                    date: [
                      'Mon, May 18',
                      'Fri, May 15',
                      'Thu, May 14',
                      'Wed, May 13',
                    ][i],
                    status: ['Present', 'Present', 'Late', 'Present'][i],
                  ),
                if (i < _students.length - 1)
                  const Divider(height: 1, color: Color(0xFFEDF0F3)),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSchedule() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(
          title: 'Class schedule',
          subtitle: _isAdmin
              ? 'View the weekly class timetable.'
              : 'Your timetable for Monday, May 18.',
          action: _isAdmin
              ? OutlinedButton.icon(
                  onPressed: () => _showMessage('Timetable export is ready.'),
                  icon: const Icon(Icons.download_outlined, size: 18),
                  label: const Text('Export'),
                )
              : null,
        ),
        const SizedBox(height: 20),
        _Panel(
          title: _isAdmin ? 'Grade 10 timetable' : 'Monday classes',
          subtitle: 'Room and lesson details',
          child: const Column(
            children: [
              _ScheduleRow(
                time: '08:00',
                subject: 'Mathematics',
                teacher: 'Mr. Ibrahim · Room 204',
                color: Color(0xFF6875C5),
              ),
              Divider(height: 1, color: Color(0xFFEDF0F3)),
              _ScheduleRow(
                time: '09:30',
                subject: 'English Language',
                teacher: 'Ms. Asha · Room 105',
                color: Color(0xFFE19A44),
              ),
              Divider(height: 1, color: Color(0xFFEDF0F3)),
              _ScheduleRow(
                time: '11:00',
                subject: 'Biology',
                teacher: 'Dr. Farah · Science Lab',
                color: _teal,
              ),
              Divider(height: 1, color: Color(0xFFEDF0F3)),
              _ScheduleRow(
                time: '13:00',
                subject: 'History',
                teacher: 'Mr. Ali · Room 208',
                color: Color(0xFFD4766B),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStudentSchedule() {
    return _Panel(
      title: 'Today’s classes',
      subtitle: 'Monday, May 18',
      trailing: TextButton(
        onPressed: () => setState(() => _section = PortalSection.schedule),
        child: const Text('Full schedule'),
      ),
      child: const Column(
        children: [
          _ScheduleRow(
            time: '08:00',
            subject: 'Mathematics',
            teacher: 'Mr. Ibrahim · Room 204',
            color: Color(0xFF6875C5),
          ),
          Divider(height: 1, color: Color(0xFFEDF0F3)),
          _ScheduleRow(
            time: '09:30',
            subject: 'English Language',
            teacher: 'Ms. Asha · Room 105',
            color: Color(0xFFE19A44),
          ),
          Divider(height: 1, color: Color(0xFFEDF0F3)),
          _ScheduleRow(
            time: '11:00',
            subject: 'Biology',
            teacher: 'Dr. Farah · Science Lab',
            color: _teal,
          ),
        ],
      ),
    );
  }

  Widget _buildAnnouncements() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(
          title: 'Announcements',
          subtitle: 'School news and important updates.',
          action: _isAdmin
              ? FilledButton.icon(
                  onPressed: _showAnnouncementDialog,
                  icon: const Icon(Icons.add_rounded, size: 19),
                  label: const Text('New announcement'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _navy,
                    foregroundColor: Colors.white,
                  ),
                )
              : null,
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < _announcements.length; i++) ...[
          _AnnouncementCard(announcement: _announcements[i]),
          if (i < _announcements.length - 1) const SizedBox(height: 14),
        ],
      ],
    );
  }

  void _showAddStudentDialog() {
    var name = '';
    var studentId = '';
    final formKey = GlobalKey<FormState>();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add student'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                onChanged: (value) => name = value,
                decoration: const InputDecoration(labelText: 'Full name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a student name'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                onChanged: (value) => studentId = value,
                decoration: const InputDecoration(labelText: 'Student ID'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a student ID'
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              setState(
                () => _students.add(
                  _Student(name.trim(), studentId.trim(), 'Grade 10', true),
                ),
              );
              Navigator.pop(context);
              _showMessage('Student added to the directory.');
            },
            child: const Text('Add student'),
          ),
        ],
      ),
    );
  }

  void _showAddResultDialog() {
    var studentName = '';
    var subject = '';
    var scoreValue = '';
    final formKey = GlobalKey<FormState>();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter exam result'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                onChanged: (value) => studentName = value,
                decoration: const InputDecoration(labelText: 'Student name'),
                validator: _requiredValue,
              ),
              const SizedBox(height: 12),
              TextFormField(
                onChanged: (value) => subject = value,
                decoration: const InputDecoration(labelText: 'Subject'),
                validator: _requiredValue,
              ),
              const SizedBox(height: 12),
              TextFormField(
                onChanged: (value) => scoreValue = value,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Score (%)',
                  hintText: '0–100',
                ),
                validator: (value) {
                  final score = double.tryParse(value ?? '');
                  if (score == null || score < 0 || score > 100) {
                    return 'Enter a score from 0 to 100';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              final score = double.parse(scoreValue);
              setState(
                () => _results.insert(
                  0,
                  _ExamResult(
                    subject.trim(),
                    studentName.trim(),
                    _gradeFor(score),
                    '${score.toStringAsFixed(score % 1 == 0 ? 0 : 1)}%',
                    'Today',
                  ),
                ),
              );
              Navigator.pop(context);
              _showMessage('Exam result saved.');
            },
            child: const Text('Save result'),
          ),
        ],
      ),
    );
  }

  void _showAnnouncementDialog() {
    var title = '';
    var message = '';
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New announcement'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              onChanged: (value) => title = value,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (value) => message = value,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Message'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (title.trim().isEmpty || message.trim().isEmpty) {
                _showMessage('Enter a title and message.');
                return;
              }
              setState(
                () => _announcements.insert(
                  0,
                  _Announcement(
                    'NEW UPDATE',
                    title.trim(),
                    message.trim(),
                    'Today',
                    Icons.campaign_outlined,
                    _teal,
                  ),
                ),
              );
              Navigator.pop(context);
              _showMessage('Announcement published.');
            },
            child: const Text('Publish'),
          ),
        ],
      ),
    );
  }

  void _showStudentDetails(_Student student) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(student.name),
        content: Text(
          'Student ID: ${student.id}\nClass: ${student.grade}\nStatus: ${student.present ? 'Present today' : 'Absent today'}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

String? _requiredValue(String? value) =>
    value == null || value.trim().isEmpty ? 'This field is required' : null;

String _gradeFor(double score) {
  if (score >= 90) return 'A';
  if (score >= 80) return 'B';
  if (score >= 70) return 'C';
  if (score >= 60) return 'D';
  return 'F';
}

String _sectionTitle(PortalSection section) {
  switch (section) {
    case PortalSection.overview:
      return 'Overview';
    case PortalSection.students:
      return 'Students';
    case PortalSection.exams:
      return 'Exams & results';
    case PortalSection.attendance:
      return 'Attendance';
    case PortalSection.schedule:
      return 'Class schedule';
    case PortalSection.announcements:
      return 'Announcements';
  }
}

IconData _sectionIcon(PortalSection section) {
  switch (section) {
    case PortalSection.overview:
      return Icons.grid_view_rounded;
    case PortalSection.students:
      return Icons.groups_2_outlined;
    case PortalSection.exams:
      return Icons.assignment_outlined;
    case PortalSection.attendance:
      return Icons.fact_check_outlined;
    case PortalSection.schedule:
      return Icons.calendar_month_outlined;
    case PortalSection.announcements:
      return Icons.campaign_outlined;
  }
}

class _SmallLogo extends StatelessWidget {
  const _SmallLogo();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 38,
        height: 38,
        child: Image.network(
          _logoUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: const Color(0xFFE2F2F1),
            alignment: Alignment.center,
            child: const Icon(Icons.school_rounded, color: _teal),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
    required this.tint,
    required this.color,
  });

  final String label;
  final String value;
  final String detail;
  final IconData icon;
  final Color tint;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDF0F3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF7C8998),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: color),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: _navy,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            detail,
            style: const TextStyle(color: Color(0xFF8995A4), fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDF0F3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: _navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle case final subtitle?) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0xFF8995A4),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.subtitle,
    this.action,
  });

  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 12,
      children: [
        SizedBox(
          width: MediaQuery.sizeOf(context).width < 520 ? 300 : 500,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _navy,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFF7C8998), fontSize: 14),
              ),
            ],
          ),
        ),
        ?action,
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF748194), fontSize: 12),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: _navy,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({
    required this.day,
    required this.month,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final String day;
  final String month;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 45,
          height: 50,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                day,
                style: TextStyle(
                  color: color,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                month,
                style: TextStyle(
                  color: color,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _navy,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFF8995A4), fontSize: 10),
              ),
            ],
          ),
        ),
        const Icon(
          Icons.chevron_right_rounded,
          size: 19,
          color: Color(0xFFAAB3BE),
        ),
      ],
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String time;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: color, size: 19),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _navy,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFF8995A4), fontSize: 10),
              ),
            ],
          ),
        ),
        Text(
          time,
          style: const TextStyle(color: Color(0xFF9AA5B2), fontSize: 10),
        ),
      ],
    );
  }
}

class _Student {
  _Student(this.name, this.id, this.grade, this.present);

  final String name;
  final String id;
  final String grade;
  bool present;
}

class _ExamResult {
  const _ExamResult(
    this.subject,
    this.assessment,
    this.grade,
    this.score,
    this.date,
  );

  final String subject;
  final String assessment;
  final String grade;
  final String score;
  final String date;
}

class _StudentRow extends StatelessWidget {
  const _StudentRow({required this.student, required this.onTap});

  final _Student student;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 3),
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFEAF4F3),
          child: Text(
            student.name[0],
            style: const TextStyle(color: _teal, fontWeight: FontWeight.w700),
          ),
        ),
        title: Text(
          student.name,
          style: const TextStyle(
            color: _navy,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          '${student.id} · ${student.grade}',
          style: const TextStyle(color: Color(0xFF8995A4), fontSize: 11),
        ),
        trailing: _StatusPill(
          label: student.present ? 'Present' : 'Absent',
          positive: student.present,
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.result});

  final _ExamResult result;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4F3),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(Icons.menu_book_outlined, color: _teal, size: 19),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.subject,
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${result.assessment} · ${result.date}',
                  style: const TextStyle(
                    color: Color(0xFF8995A4),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Text(
            result.score,
            style: const TextStyle(
              color: _navy,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 9),
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4F3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              result.grade,
              style: const TextStyle(
                color: _teal,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceAdminRow extends StatelessWidget {
  const _AttendanceAdminRow({required this.student, required this.onToggle});

  final _Student student;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 0),
      leading: CircleAvatar(
        radius: 17,
        backgroundColor: const Color(0xFFEAF4F3),
        child: Text(
          student.name[0],
          style: const TextStyle(
            color: _teal,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      title: Text(
        student.name,
        style: const TextStyle(
          color: _navy,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        student.id,
        style: const TextStyle(color: Color(0xFF8995A4), fontSize: 10),
      ),
      trailing: TextButton(
        onPressed: onToggle,
        child: Text(
          student.present ? 'Present' : 'Absent',
          style: TextStyle(
            color: student.present ? _teal : const Color(0xFFD4766B),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _AttendanceStudentRow extends StatelessWidget {
  const _AttendanceStudentRow({required this.date, required this.status});

  final String date;
  final String status;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 0),
      leading: const Icon(
        Icons.calendar_today_outlined,
        color: Color(0xFF8995A4),
        size: 19,
      ),
      title: Text(
        date,
        style: const TextStyle(
          color: _navy,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: _StatusPill(label: status, positive: status == 'Present'),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.positive});

  final String label;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final color = positive ? _teal : const Color(0xFFD4766B);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({
    required this.time,
    required this.subject,
    required this.teacher,
    required this.color,
  });

  final String time;
  final String subject;
  final String teacher;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          SizedBox(
            width: 53,
            child: Text(
              time,
              style: const TextStyle(
                color: Color(0xFF758294),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            width: 3,
            height: 36,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject,
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  teacher,
                  style: const TextStyle(
                    color: Color(0xFF8995A4),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: Color(0xFFAAB3BE),
          ),
        ],
      ),
    );
  }
}

class _Announcement {
  const _Announcement(
    this.category,
    this.title,
    this.body,
    this.date,
    this.icon,
    this.color,
  );

  final String category;
  final String title;
  final String body;
  final String date;
  final IconData icon;
  final Color color;
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({required this.announcement});

  final _Announcement announcement;

  @override
  Widget build(BuildContext context) {
    final category = announcement.category;
    final title = announcement.title;
    final body = announcement.body;
    final date = announcement.date;
    final icon = announcement.icon;
    final color = announcement.color;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDF0F3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category,
                  style: TextStyle(
                    color: color,
                    fontSize: 9,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  body,
                  style: const TextStyle(
                    color: Color(0xFF748194),
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  date,
                  style: const TextStyle(
                    color: Color(0xFF9AA5B2),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
