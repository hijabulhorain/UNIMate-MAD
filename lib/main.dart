import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'services/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const UniMateApp());
}

const navy = Color(0xFF172554);
const blue = Color(0xFF2563EB);
const teal = Color(0xFF14B8A6);
const bg = Color(0xFFF5F7FB);

class UniMateApp extends StatelessWidget {
  const UniMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'UniMate',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        appBarTheme: const AppBarTheme(
          backgroundColor: bg,
          foregroundColor: navy,
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE5EAF2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: blue, width: 1.5),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}


class Subject {
  String? id;
  String name, code, teacher;

  Subject(
      this.name,
      this.code,
      this.teacher, {
        this.id,
      });
}


class StudyTask {
  String title, description, subject, deadline;
  bool completed;
  StudyTask(this.title, this.description, this.subject, this.deadline,
      {this.completed = false});
}

class StudyNote {
  String title, content;
  StudyNote(this.title, this.content);
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const LoginScreen()));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            height: 88, width: 88,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26)),
            child: const Icon(Icons.school_rounded, color: blue, size: 52),
          ),
          const SizedBox(height: 20),
          const Text('UniMate', style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Your studies, organized.', style: TextStyle(color: Colors.white70, fontSize: 15)),
          const SizedBox(height: 42),
          const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: teal, strokeWidth: 2.5)),
        ]),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  final email = TextEditingController();
  final password = TextEditingController();


  void login() async {

    if (email.text.trim().isEmpty || password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please enter your email and password.')
          )
      );
      return;
    }

    String? error = await _authService.loginUser(
      email.text.trim(),
      password.text,
    );

    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error))
      );
      return;
    }

    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!mounted) return;

      Map<String, dynamic> data =
          doc.data() as Map<String, dynamic>? ?? {};

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => UniMateHome(
            studentName: (data['name'] ?? user.displayName ?? '').toString(),
            studentEmail: data['email'] ?? user.email ?? '',
            studentSemester: data['semester'] ?? '',
          ),
        ),
      );

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to load profile: $e'))
      );
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(26),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(child: Container(
                height: 72, width: 72,
                decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(22)),
                child: const Icon(Icons.school_rounded, color: Colors.white, size: 42),
              )),
              const SizedBox(height: 25),
              const Center(child: Text('Welcome Back!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: navy))),
              const SizedBox(height: 8),
              const Center(child: Text('Login to continue to UniMate', style: TextStyle(color: Colors.blueGrey))),
              const SizedBox(height: 34),
              const FieldLabel('Email Address'),
              TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'Enter your email', prefixIcon: Icon(Icons.email_outlined))),
              const SizedBox(height: 18),
              const FieldLabel('Password'),
              TextField(controller: password, obscureText: true, decoration: const InputDecoration(hintText: 'Enter your password', prefixIcon: Icon(Icons.lock_outline))),
              const SizedBox(height: 25),
              PrimaryButton(text: 'Login', onPressed: login),
              const SizedBox(height: 18),
              Center(child: Wrap(children: [
                const Text("Don't have an account? "),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                  child: const Text('Register', style: TextStyle(color: blue, fontWeight: FontWeight.bold)),
                ),
              ])),
            ]),
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final name = TextEditingController(), email = TextEditingController(),
      password = TextEditingController(), semester = TextEditingController();

  @override
  void dispose() {
    name.dispose(); email.dispose(); password.dispose(); semester.dispose();
    super.dispose();
  }


  Future<void> register() async {
    if ([name, email, password, semester]
        .any((c) => c.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please complete all fields.')
        ),
      );
      return;
    }

    String? error = await AuthService().registerUser(
      name.text.trim(),
      email.text.trim(),
      password.text,
      semester.text.trim(),
    );

    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }
    final newUser = FirebaseAuth.instance.currentUser;
    if (newUser != null) {
      await newUser.updateDisplayName(name.text.trim());
      await FirebaseFirestore.instance
          .collection('users')
          .doc(newUser.uid)
          .set({
        'name': name.text.trim(),
        'email': email.text.trim(),
        'semester': semester.text.trim(),
      }, SetOptions(merge: true));
    }

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => UniMateHome(
          studentName: name.text.trim(),
          studentEmail: email.text.trim(),
          studentSemester: semester.text.trim(),
        ),
      ),
          (route) => false,
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: ListView(padding: const EdgeInsets.all(22), children: [
        const Text('Join UniMate', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold, color: navy)),
        const SizedBox(height: 8),
        const Text('Create your student account to get started.', style: TextStyle(color: Colors.blueGrey)),
        const SizedBox(height: 26),
        const FieldLabel('Full Name'),
        TextField(controller: name, decoration: const InputDecoration(hintText: 'Enter your full name', prefixIcon: Icon(Icons.person_outline))),
        const SizedBox(height: 16),
        const FieldLabel('Email Address'),
        TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'Enter your email', prefixIcon: Icon(Icons.email_outlined))),
        const SizedBox(height: 16),
        const FieldLabel('Password'),
        TextField(controller: password, obscureText: true, decoration: const InputDecoration(hintText: 'Create a password', prefixIcon: Icon(Icons.lock_outline))),
        const SizedBox(height: 16),
        const FieldLabel('Current Semester'),
        TextField(controller: semester, decoration: const InputDecoration(hintText: 'e.g. BS-IT 6', prefixIcon: Icon(Icons.school_outlined))),
        const SizedBox(height: 25),
        PrimaryButton(text: 'Create Account', onPressed: register),
      ]),
    );
  }
}

class UniMateHome extends StatefulWidget {
  final String studentName, studentEmail, studentSemester;
  const UniMateHome({super.key, this.studentName = 'Hijab ul Horain', this.studentEmail = 'student@example.com', this.studentSemester = 'BS-IT 6'});
  @override
  State<UniMateHome> createState() => _UniMateHomeState();
}

class _UniMateHomeState extends State<UniMateHome> {
  int selected = 0;
  late String studentName, studentEmail, studentSemester;
  final List<Subject> subjects = [];
  final DatabaseService _dbService = DatabaseService();
  bool subjectsLoading = true;

  // FIX 1: generic confirm-delete used by Tasks and Notes: deleteItem('task', () => ...)
  Future<void> deleteItem(String type, VoidCallback onDelete) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete $type?'),
        content: Text('Are you sure you want to delete this $type?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) onDelete();
  }

  final List<StudyTask> tasks = [
    StudyTask('MAD UI Assignment', 'Complete the UniMate interface.', 'Mobile Application Development', '12 Nov 2026'),
    StudyTask('AI Lab Work', 'Prepare the practical lab task.', 'Artificial Intelligence', '14 Nov 2026'),
    StudyTask('Big Data Quiz', 'Revise Hadoop and Spark.', 'Big Data Analytics', '16 Nov 2026', completed: true),
  ];
  final List<StudyNote> notes = [
    StudyNote('Flutter Widgets', 'Scaffold provides the basic visual structure of a Flutter screen.'),
    StudyNote('AI Revision', 'Artificial Intelligence focuses on building systems that perform intelligent tasks.'),
  ];

  @override

  void initState() {
    super.initState();

    studentName = widget.studentName;
    studentEmail = widget.studentEmail;
    studentSemester = widget.studentSemester;

    loadStudentProfile();
    loadSubjects();
  }
  Future<void> loadStudentProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final d = doc.data() ?? {};

      String pick(List<String> keys) {
        for (final k in keys) {
          final v = d[k]?.toString().trim() ?? '';
          if (v.isNotEmpty) return v;
        }
        return '';
      }

      final fromDb = pick(['name', 'username', 'fullName', 'full_name']);
      final resolved =
      fromDb.isNotEmpty ? fromDb : (user.displayName?.trim() ?? '');
      final sem = pick(['semester']);

      if (!mounted) return;

      setState(() {
        if (resolved.isNotEmpty) studentName = resolved;
        if (sem.isNotEmpty) studentSemester = sem;
      });
    } catch (e) {
      debugPrint('loadStudentProfile error: $e');
    }
  }
  Future<void> loadSubjects() async {
    try {
      final snapshot = await _dbService.getSubjects().first;

      final loadedSubjects = snapshot.docs.map((doc) {
        // FIX 2: explicit cast so this compiles whatever snapshot type the service returns
        final data = doc.data() as Map<String, dynamic>;

        return Subject(
          data['name'] ?? '',
          data['code'] ?? '',
          data['teacher'] ?? '',
          id: doc.id,
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        subjects
          ..clear()
          ..addAll(loadedSubjects);
        subjectsLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        subjectsLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to load subjects: $e')),
      );
    }
  }

  void refresh() => setState(() {});


  Future<void> openSubjectForm([int? index]) async {
    final result = await Navigator.push<Subject>(
      context,
      MaterialPageRoute(
        builder: (_) => SubjectForm(
          subject: index == null ? null : subjects[index],
        ),
      ),
    );

    if (result == null) return;

    try {
      if (index == null) {
        // Add new subject to Firebase
        await _dbService.addSubject({
          'name': result.name,
          'code': result.code,
          'teacher': result.teacher,
        });
      } else {
        // Update existing subject in Firebase
        final subjectId = subjects[index].id;

        if (subjectId == null) {
          throw Exception('Subject ID not found.');
        }

        await _dbService.updateSubject(subjectId, {
          'name': result.name,
          'code': result.code,
          'teacher': result.teacher,
        });
      }

      await loadSubjects();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            index == null
                ? 'Subject added successfully!'
                : 'Subject updated successfully!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save subject: $e')),
      );
    }
  }


  void openTaskForm([int? index]) async {
    final result = await Navigator.push<StudyTask>(context, MaterialPageRoute(builder: (_) => TaskForm(task: index == null ? null : tasks[index], subjectNames: subjects.map((s) => s.name).toList())));
    if (result != null) setState(() { if (index == null) { tasks.add(result); } else { tasks[index] = result; } });
  }

  void openNoteForm([int? index]) async {
    final result = await Navigator.push<StudyNote>(context, MaterialPageRoute(builder: (_) => NoteForm(note: index == null ? null : notes[index])));
    if (result != null) setState(() { if (index == null) { notes.add(result); } else { notes[index] = result; } });
  }


  Future<void> deleteSubject(int index) async {
    final subject = subjects[index];

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete subject?'),
        content: Text('Are you sure you want to delete ${subject.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      if (subject.id == null) {
        throw Exception('Subject ID not found.');
      }

      await _dbService.deleteSubject(subject.id!);
      await loadSubjects();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Subject deleted successfully!')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to delete subject: $e')),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(name: studentName, subjects: subjects, tasks: tasks, notes: notes, goTo: (i) => setState(() => selected = i)),
      subjectsLoading
          ? const Center(child: CircularProgressIndicator())
          : SubjectsPage(
        subjects: subjects,
        onAdd: () => openSubjectForm(),
        onEdit: openSubjectForm,
        onDelete: deleteSubject,
      ),
      TasksPage(tasks: tasks, onAdd: () => openTaskForm(), onEdit: openTaskForm, onDelete: (i) => deleteItem('task', () => setState(() => tasks.removeAt(i))), onToggle: (i, value) => setState(() => tasks[i].completed = value)),
      NotesPage(notes: notes, onAdd: () => openNoteForm(), onEdit: openNoteForm, onDelete: (i) => deleteItem('note', () => setState(() => notes.removeAt(i)))),
      // FIX 4: sign out of Firebase on logout
      ProfilePage(name: studentName, email: studentEmail, semester: studentSemester,  onEdit: (n, e, s) async {
    setState(() { studentName = n; studentEmail = e; studentSemester = s; });
    final u = FirebaseAuth.instance.currentUser;
    if (u != null) {
    await u.updateDisplayName(n);
    await FirebaseFirestore.instance.collection('users').doc(u.uid).set({
    'name': n,
    'email': e,
    'semester': s,
    }, SetOptions(merge: true));
    }
    }, onLogout: () async {
        await FirebaseAuth.instance.signOut();
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
      }),
    ];
    return Scaffold(
      body: SafeArea(child: pages[selected]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (i) => setState(() => selected = i),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE5EEFF),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.menu_book_rounded), label: 'Subjects'),
          NavigationDestination(icon: Icon(Icons.check_circle_outline), label: 'Tasks'),
          NavigationDestination(icon: Icon(Icons.note_alt_outlined), label: 'Notes'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  final String name;
  final List<Subject> subjects;
  final List<StudyTask> tasks;
  final List<StudyNote> notes;
  final ValueChanged<int> goTo;
  const DashboardPage({super.key, required this.name, required this.subjects, required this.tasks, required this.notes, required this.goTo});

  @override
  Widget build(BuildContext context) {
    final pending = tasks.where((t) => !t.completed).length;
    final completed = tasks.where((t) => t.completed).length;
    final upcoming = tasks.where((t) => !t.completed).take(3).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 24), children: [
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('UNIMATE', style: TextStyle(color: blue, fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 12)),
          const SizedBox(height: 5),
          Text('Hello, ${name.split(' ').first} 👋', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: navy)),
          const Text('Stay focused and organized today.', style: TextStyle(color: Colors.blueGrey)),
        ])),
        CircleAvatar(radius: 25, backgroundColor: const Color(0xFFE5EEFF), child: Text(name.isEmpty ? 'U' : name[0].toUpperCase(), style: const TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 20))),
      ]),
      const SizedBox(height: 22),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [navy, Color(0xFF294B91)]), borderRadius: BorderRadius.circular(22)),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.school_rounded, color: Colors.white70, size: 28),
          SizedBox(height: 14),
          Text('Your academic space', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 5),
          Text('Keep your subjects, tasks and notes together.', style: TextStyle(color: Colors.white70)),
        ]),
      ),
      const SizedBox(height: 22),
      const SectionHeading('Academic Overview'),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: StatCard(title: 'Subjects', value: '${subjects.length}', icon: Icons.menu_book_rounded, color: blue)),
        const SizedBox(width: 10),
        Expanded(child: StatCard(title: 'Pending', value: '$pending', icon: Icons.pending_actions_rounded, color: const Color(0xFFE99A28))),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: StatCard(title: 'Completed', value: '$completed', icon: Icons.task_alt_rounded, color: teal)),
        const SizedBox(width: 10),
        Expanded(child: StatCard(title: 'Notes', value: '${notes.length}', icon: Icons.note_alt_rounded, color: const Color(0xFF8B5CF6))),
      ]),
      const SizedBox(height: 24),
      const SectionHeading('Quick Access'),
      const SizedBox(height: 12),
      Row(children: [
        QuickTile(title: 'Subjects', icon: Icons.menu_book_rounded, onTap: () => goTo(1)),
        const SizedBox(width: 10),
        QuickTile(title: 'Tasks', icon: Icons.checklist_rounded, onTap: () => goTo(2)),
        const SizedBox(width: 10),
        QuickTile(title: 'Notes', icon: Icons.sticky_note_2_outlined, onTap: () => goTo(3)),
      ]),
      const SizedBox(height: 24),
      SectionHeading('Upcoming Deadlines', action: 'View tasks', onTap: () => goTo(2)),
      const SizedBox(height: 10),
      if (upcoming.isEmpty)
        const EmptyState(text: 'No pending tasks. You are all caught up!'),
      ...upcoming.map((t) => TaskPreview(task: t)),
    ]);
  }
}

class SubjectsPage extends StatefulWidget {
  final List<Subject> subjects;
  final VoidCallback onAdd;
  final ValueChanged<int> onEdit, onDelete;
  const SubjectsPage({super.key, required this.subjects, required this.onAdd, required this.onEdit, required this.onDelete});
  @override
  State<SubjectsPage> createState() => _SubjectsPageState();
}

class _SubjectsPageState extends State<SubjectsPage> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final items = widget.subjects.where((s) => '${s.name} ${s.code} ${s.teacher}'.toLowerCase().contains(query.toLowerCase())).toList();
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(title: const Text('My Subjects', style: TextStyle(fontWeight: FontWeight.bold)), actions: [IconButton(onPressed: widget.onAdd, icon: const Icon(Icons.add_circle, color: blue, size: 29))]),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(18, 8, 18, 16), child: TextField(onChanged: (v) => setState(() => query = v), decoration: const InputDecoration(hintText: 'Search subjects...', prefixIcon: Icon(Icons.search)))),
        Expanded(child: items.isEmpty ? const EmptyState(text: 'No subjects found. Add your first subject.') : ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 18), itemCount: items.length, itemBuilder: (_, i) {
          final subject = items[i]; final index = widget.subjects.indexOf(subject);
          return CardTile(child: Row(children: [
            const IconBox(icon: Icons.menu_book_rounded, color: blue),
            const SizedBox(width: 13),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(subject.name, style: const TextStyle(fontWeight: FontWeight.bold, color: navy)),
              const SizedBox(height: 4),
              Text('${subject.code} • ${subject.teacher}', style: const TextStyle(color: Colors.blueGrey, fontSize: 12)),
            ])),
            PopupMenuButton<String>(onSelected: (v) { if (v == 'edit') { widget.onEdit(index); } else { widget.onDelete(index); } }, itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'delete', child: Text('Delete'))]),
          ]));
        })),
      ]),
      floatingActionButton: FloatingActionButton.extended(onPressed: widget.onAdd, backgroundColor: navy, foregroundColor: Colors.white, icon: const Icon(Icons.add), label: const Text('Add Subject')),
    );
  }
}

class TasksPage extends StatefulWidget {
  final List<StudyTask> tasks;
  final VoidCallback onAdd;
  final ValueChanged<int> onEdit, onDelete;
  final void Function(int, bool) onToggle;
  const TasksPage({super.key, required this.tasks, required this.onAdd, required this.onEdit, required this.onDelete, required this.onToggle});
  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  String filter = 'All', query = '';
  @override
  Widget build(BuildContext context) {
    final items = widget.tasks.asMap().entries.where((entry) {
      final t = entry.value;
      final matchesFilter = filter == 'All' || (filter == 'Pending' && !t.completed) || (filter == 'Completed' && t.completed);
      final matchesSearch = '${t.title} ${t.subject}'.toLowerCase().contains(query.toLowerCase());
      return matchesFilter && matchesSearch;
    }).toList();
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(title: const Text('Tasks & Assignments', style: TextStyle(fontWeight: FontWeight.bold))),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(18, 8, 18, 12), child: TextField(onChanged: (v) => setState(() => query = v), decoration: const InputDecoration(hintText: 'Search tasks...', prefixIcon: Icon(Icons.search)))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: Row(children: ['All', 'Pending', 'Completed'].map((f) => Expanded(child: Padding(padding: const EdgeInsets.only(right: 7), child: ChoiceChip(label: Center(child: Text(f)), selected: filter == f, onSelected: (_) => setState(() => filter = f))))).toList())),
        Expanded(child: items.isEmpty ? const EmptyState(text: 'No tasks found.') : ListView.builder(padding: const EdgeInsets.fromLTRB(18, 8, 18, 90), itemCount: items.length, itemBuilder: (_, i) {
          final entry = items[i]; final t = entry.value; final index = entry.key;
          return CardTile(child: Row(children: [
            Checkbox(value: t.completed, activeColor: teal, onChanged: (v) => widget.onToggle(index, v ?? false)),
            const SizedBox(width: 5),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.title, style: TextStyle(fontWeight: FontWeight.bold, color: navy, decoration: t.completed ? TextDecoration.lineThrough : null)),
              const SizedBox(height: 4),
              Text(t.subject, style: const TextStyle(color: Colors.blueGrey, fontSize: 12)),
              const SizedBox(height: 6),
              Row(children: [const Icon(Icons.calendar_today_outlined, size: 13, color: blue), const SizedBox(width: 5), Text(t.deadline, style: const TextStyle(fontSize: 12, color: Colors.blueGrey))]),
            ])),
            PopupMenuButton<String>(onSelected: (v) { if (v == 'edit') { widget.onEdit(index); } else { widget.onDelete(index); } }, itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'delete', child: Text('Delete'))]),
          ]));
        })),
      ]),
      floatingActionButton: FloatingActionButton.extended(onPressed: widget.onAdd, backgroundColor: navy, foregroundColor: Colors.white, icon: const Icon(Icons.add), label: const Text('Add Task')),
    );
  }
}

class NotesPage extends StatefulWidget {
  final List<StudyNote> notes;
  final VoidCallback onAdd;
  final ValueChanged<int> onEdit, onDelete;
  const NotesPage({super.key, required this.notes, required this.onAdd, required this.onEdit, required this.onDelete});
  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final items = widget.notes.asMap().entries.where((e) => '${e.value.title} ${e.value.content}'.toLowerCase().contains(query.toLowerCase())).toList();
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(title: const Text('My Notes', style: TextStyle(fontWeight: FontWeight.bold))),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(18, 8, 18, 14), child: TextField(onChanged: (v) => setState(() => query = v), decoration: const InputDecoration(hintText: 'Search notes...', prefixIcon: Icon(Icons.search)))),
        Expanded(child: items.isEmpty ? const EmptyState(text: 'No notes found. Create your first note.') : ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 18), itemCount: items.length, itemBuilder: (_, i) {
          final entry = items[i]; final note = entry.value; final index = entry.key;
          return CardTile(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const IconBox(icon: Icons.sticky_note_2_outlined, color: Color(0xFF8B5CF6)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(note.title, style: const TextStyle(fontWeight: FontWeight.bold, color: navy)),
              const SizedBox(height: 6),
              Text(note.content, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.blueGrey, height: 1.4)),
            ])),
            PopupMenuButton<String>(onSelected: (v) { if (v == 'edit') { widget.onEdit(index); } else { widget.onDelete(index); } }, itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'delete', child: Text('Delete'))]),
          ]));
        })),
      ]),
      floatingActionButton: FloatingActionButton.extended(onPressed: widget.onAdd, backgroundColor: navy, foregroundColor: Colors.white, icon: const Icon(Icons.add), label: const Text('Add Note')),
    );
  }
}

class ProfilePage extends StatelessWidget {
  final String name, email, semester;
  final void Function(String, String, String) onEdit;
  final VoidCallback onLogout;
  const ProfilePage({super.key, required this.name, required this.email, required this.semester, required this.onEdit, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('My Profile', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: navy)),
      const SizedBox(height: 25),
      Center(child: CircleAvatar(radius: 43, backgroundColor: const Color(0xFFE5EEFF), child: Text(name.isEmpty ? 'U' : name[0].toUpperCase(), style: const TextStyle(fontSize: 32, color: navy, fontWeight: FontWeight.bold)))),
      const SizedBox(height: 12),
      Center(child: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: navy))),
      Center(child: Text(email, style: const TextStyle(color: Colors.blueGrey))),
      const SizedBox(height: 25),
      CardTile(child: Column(children: [
        ProfileInfo(icon: Icons.person_outline, label: 'Full Name', value: name),
        const Divider(height: 22),
        ProfileInfo(icon: Icons.email_outlined, label: 'Email Address', value: email),
        const Divider(height: 22),
        ProfileInfo(icon: Icons.school_outlined, label: 'Semester', value: semester),
      ])),
      const SizedBox(height: 18),
      OutlinedButton.icon(onPressed: () async {
        final result = await Navigator.push<List<String>>(context, MaterialPageRoute(builder: (_) => ProfileEditForm(name: name, email: email, semester: semester)));
        if (result != null) onEdit(result[0], result[1], result[2]);
      }, icon: const Icon(Icons.edit_outlined), label: const Text('Edit Profile'), style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(15), foregroundColor: navy)),
      const SizedBox(height: 10),
      OutlinedButton.icon(onPressed: () => showDialog(context: context, builder: (_) => AlertDialog(title: const Text('Logout'), content: const Text('Are you sure you want to logout?'), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), TextButton(onPressed: () { Navigator.pop(context); onLogout(); }, child: const Text('Logout', style: TextStyle(color: Colors.red)))])), icon: const Icon(Icons.logout_rounded), label: const Text('Logout'), style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(15), foregroundColor: Colors.red)),
    ]);
  }
}

class SubjectForm extends StatefulWidget {
  final Subject? subject;
  const SubjectForm({super.key, this.subject});
  @override
  State<SubjectForm> createState() => _SubjectFormState();
}
class _SubjectFormState extends State<SubjectForm> {
  late TextEditingController name, code, teacher;
  @override
  void initState() { super.initState(); name = TextEditingController(text: widget.subject?.name ?? ''); code = TextEditingController(text: widget.subject?.code ?? ''); teacher = TextEditingController(text: widget.subject?.teacher ?? ''); }
  @override
  void dispose() { name.dispose(); code.dispose(); teacher.dispose(); super.dispose(); }
  void save() {
    if ([name, code, teacher].any((c) => c.text.trim().isEmpty)) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please complete all fields.'))); return; }
    Navigator.pop(context, Subject(name.text.trim(), code.text.trim(), teacher.text.trim()));
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.subject == null ? 'Add Subject' : 'Edit Subject')), body: ListView(padding: const EdgeInsets.all(20), children: [
    const FieldLabel('Subject Name'), TextField(controller: name, decoration: const InputDecoration(hintText: 'e.g. Mobile Application Development')),
    const SizedBox(height: 16), const FieldLabel('Subject Code'), TextField(controller: code, decoration: const InputDecoration(hintText: 'e.g. CSL-341')),
    const SizedBox(height: 16), const FieldLabel('Teacher Name'), TextField(controller: teacher, decoration: const InputDecoration(hintText: 'Enter teacher name')),
    const SizedBox(height: 25), PrimaryButton(text: 'Save Subject', onPressed: save),
  ]));
}

class TaskForm extends StatefulWidget {
  final StudyTask? task;
  final List<String> subjectNames;
  const TaskForm({super.key, this.task, required this.subjectNames});
  @override
  State<TaskForm> createState() => _TaskFormState();
}
class _TaskFormState extends State<TaskForm> {
  late TextEditingController title, description, deadline;
  String? subject;
  bool completed = false;
  @override
  void initState() { super.initState(); title = TextEditingController(text: widget.task?.title ?? ''); description = TextEditingController(text: widget.task?.description ?? ''); deadline = TextEditingController(text: widget.task?.deadline ?? ''); subject = widget.task?.subject ?? (widget.subjectNames.isNotEmpty ? widget.subjectNames.first : null); completed = widget.task?.completed ?? false; }
  @override
  void dispose() { title.dispose(); description.dispose(); deadline.dispose(); super.dispose(); }
  Future<void> pickDate() async {
    final date = await showDatePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime(2035), initialDate: DateTime.now());
    if (date != null) deadline.text = '${date.day}/${date.month}/${date.year}';
    setState(() {});
  }
  void save() {
    if (title.text.trim().isEmpty || description.text.trim().isEmpty || deadline.text.trim().isEmpty || subject == null) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please complete all fields.'))); return; }
    Navigator.pop(context, StudyTask(title.text.trim(), description.text.trim(), subject!, deadline.text.trim(), completed: completed));
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.task == null ? 'Add Task' : 'Edit Task')), body: ListView(padding: const EdgeInsets.all(20), children: [
    const FieldLabel('Task / Assignment Title'), TextField(controller: title, decoration: const InputDecoration(hintText: 'Enter task title')),
    const SizedBox(height: 16), const FieldLabel('Description'), TextField(controller: description, maxLines: 3, decoration: const InputDecoration(hintText: 'Enter task details')),
    // FIX 3: value is null if the saved subject isn't in the list (prevents Dropdown assertion crash)
    const SizedBox(height: 16), const FieldLabel('Subject'), DropdownButtonFormField<String>(value: widget.subjectNames.contains(subject) ? subject : null, items: widget.subjectNames.map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis))).toList(), onChanged: (v) => setState(() => subject = v), decoration: const InputDecoration(hintText: 'Select subject')),
    const SizedBox(height: 16), const FieldLabel('Deadline'), TextField(controller: deadline, readOnly: true, onTap: pickDate, decoration: const InputDecoration(hintText: 'Select deadline', prefixIcon: Icon(Icons.calendar_today_outlined))),
    SwitchListTile(title: const Text('Mark as completed'), value: completed, onChanged: (v) => setState(() => completed = v), contentPadding: EdgeInsets.zero),
    const SizedBox(height: 15), PrimaryButton(text: 'Save Task', onPressed: save),
  ]));
}

class NoteForm extends StatefulWidget {
  final StudyNote? note;
  const NoteForm({super.key, this.note});
  @override
  State<NoteForm> createState() => _NoteFormState();
}
class _NoteFormState extends State<NoteForm> {
  late TextEditingController title, content;
  @override
  void initState() { super.initState(); title = TextEditingController(text: widget.note?.title ?? ''); content = TextEditingController(text: widget.note?.content ?? ''); }
  @override
  void dispose() { title.dispose(); content.dispose(); super.dispose(); }
  void save() {
    if (title.text.trim().isEmpty || content.text.trim().isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a title and note content.'))); return; }
    Navigator.pop(context, StudyNote(title.text.trim(), content.text.trim()));
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.note == null ? 'Add Note' : 'Edit Note')), body: ListView(padding: const EdgeInsets.all(20), children: [
    const FieldLabel('Note Title'), TextField(controller: title, decoration: const InputDecoration(hintText: 'Enter note title')),
    const SizedBox(height: 16), const FieldLabel('Note Content'), TextField(controller: content, maxLines: 10, decoration: const InputDecoration(hintText: 'Write your study notes here...', alignLabelWithHint: true)),
    const SizedBox(height: 25), PrimaryButton(text: 'Save Note', onPressed: save),
  ]));
}

class ProfileEditForm extends StatefulWidget {
  final String name, email, semester;
  const ProfileEditForm({super.key, required this.name, required this.email, required this.semester});
  @override
  State<ProfileEditForm> createState() => _ProfileEditFormState();
}
class _ProfileEditFormState extends State<ProfileEditForm> {
  late TextEditingController name, email, semester;
  @override
  void initState() { super.initState(); name = TextEditingController(text: widget.name); email = TextEditingController(text: widget.email); semester = TextEditingController(text: widget.semester); }
  @override
  void dispose() { name.dispose(); email.dispose(); semester.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Edit Profile')), body: ListView(padding: const EdgeInsets.all(20), children: [
    const FieldLabel('Full Name'), TextField(controller: name, decoration: const InputDecoration()),
    const SizedBox(height: 16), const FieldLabel('Email Address'), TextField(controller: email, decoration: const InputDecoration()),
    const SizedBox(height: 16), const FieldLabel('Semester'), TextField(controller: semester, decoration: const InputDecoration()),
    const SizedBox(height: 25), PrimaryButton(text: 'Save Changes', onPressed: () {
      if ([name, email, semester].any((c) => c.text.trim().isEmpty)) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please complete all fields.'))); return; }
      Navigator.pop(context, [name.text.trim(), email.text.trim(), semester.text.trim()]);
    }),
  ]));
}

class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, color: navy)));
}

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  const PrimaryButton({super.key, required this.text, required this.onPressed});
  @override
  Widget build(BuildContext context) => SizedBox(height: 52, width: double.infinity, child: ElevatedButton(onPressed: onPressed, style: ElevatedButton.styleFrom(backgroundColor: navy, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))));
}

class SectionHeading extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onTap;
  const SectionHeading(this.title, {super.key, this.action, this.onTap});
  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: navy))),
    if (action != null) GestureDetector(onTap: onTap, child: Text(action!, style: const TextStyle(color: blue, fontWeight: FontWeight.w600, fontSize: 12))),
  ]);
}

class StatCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color color;
  const StatCard({super.key, required this.title, required this.value, required this.icon, required this.color});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFEDF0F5))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Icon(icon, color: color, size: 22), const SizedBox(height: 12),
    Text(value, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: navy)),
    Text(title, style: const TextStyle(color: Colors.blueGrey, fontSize: 12)),
  ]));
}

class QuickTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  const QuickTile({super.key, required this.title, required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => Expanded(child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(16), child: Container(padding: const EdgeInsets.symmetric(vertical: 17), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFEDF0F5))), child: Column(children: [Icon(icon, color: blue, size: 24), const SizedBox(height: 7), Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: navy, fontSize: 12))]))));
}

class CardTile extends StatelessWidget {
  final Widget child;
  const CardTile({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Container(margin: const EdgeInsets.only(bottom: 11), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFEDF0F5))), child: child);
}

class IconBox extends StatelessWidget {
  final IconData icon;
  final Color color;
  const IconBox({super.key, required this.icon, required this.color});
  @override
  Widget build(BuildContext context) => Container(height: 44, width: 44, decoration: BoxDecoration(color: color.withOpacity(.10), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: color));
}

class TaskPreview extends StatelessWidget {
  final StudyTask task;
  const TaskPreview({super.key, required this.task});
  @override
  Widget build(BuildContext context) => CardTile(child: Row(children: [
    const Icon(Icons.event_note_outlined, color: blue),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(task.title, style: const TextStyle(fontWeight: FontWeight.bold, color: navy)),
      const SizedBox(height: 4),
      Text(task.subject, style: const TextStyle(color: Colors.blueGrey, fontSize: 12)),
    ])),
    Text(task.deadline, style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
  ]));
}

class ProfileInfo extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const ProfileInfo({super.key, required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, color: blue), const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Colors.blueGrey, fontSize: 12)),
      const SizedBox(height: 3),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w600, color: navy)),
    ])),
  ]);
}

class EmptyState extends StatelessWidget {
  final String text;
  const EmptyState({super.key, required this.text});
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(30), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    const Icon(Icons.inbox_outlined, size: 48, color: Color(0xFF9AA8BD)),
    const SizedBox(height: 12),
    Text(text, textAlign: TextAlign.center, style: const TextStyle(color: Colors.blueGrey)),
  ])));
}