import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'main.dart';

class UserPage extends StatefulWidget {
  final VoidCallback? onReload;
  const UserPage({super.key, this.onReload});

  @override
  State<UserPage> createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  User? _user;
  List<double> _weights = [];
  bool _dialogShown = false;
  String? _profileImageUrl;
  List<String> _progressPhotos = [];

  @override
  void initState() {
    super.initState();
    _user = FirebaseAuth.instance.currentUser;
    _maybeShowSignInDialog();
    if (_user != null) {
      _loadSavedWeights();
    }
  }

  void _maybeShowSignInDialog() {
    if (_user == null && !_dialogShown) {
      _dialogShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _showSignInDialog());
    }
  }

  Future<void> _showSignInDialog() async {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    String? error;
    bool pigeonError = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: const Color.fromARGB(255, 255, 255, 255),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Sign In'),
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Close',
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).pop();
                  widget.onReload?.call();
                  Future.microtask(() => widget.onReload?.call());
                },
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    error!,
                    style: TextStyle(
                      color: pigeonError
                          ? const Color.fromARGB(255, 255, 0, 0)
                          : const Color.fromARGB(255, 241, 2, 2),
                    ),
                  ),
                ),
              if (pigeonError)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.of(context, rootNavigator: true).pop();
                      setState(() {
                        pigeonError = false;
                      });
                      // Try to reload user
                      await Future.delayed(const Duration(milliseconds: 100));
                      setState(() {
                        _user = FirebaseAuth.instance.currentUser;
                      });
                      if (_user == null) {
                        _dialogShown = false;
                        _maybeShowSignInDialog();
                      } else {
                        widget.onReload?.call();
                      }
                    },
                    child: const Text('Enter'),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                try {
                  final userCredential =
                      await FirebaseAuth.instance.signInWithEmailAndPassword(
                    email: emailController.text.trim(),
                    password: passwordController.text.trim(),
                  );
                  Navigator.of(context, rootNavigator: true)
                      .pop(); // Close dialog on success
                  setState(() {
                    _user = userCredential.user;
                    error = null;
                    pigeonError = false;
                  });
                  widget.onReload?.call();
                } catch (e) {
                  setState(() {
                    error = 'Sign in failed: ${e.toString()}';
                    pigeonError = true;
                  });
                }
              },
              child: const Text('Sign In'),
            ),
            TextButton(
              onPressed: () async {
                try {
                  final userCredential = await FirebaseAuth.instance
                      .createUserWithEmailAndPassword(
                    email: emailController.text.trim(),
                    password: passwordController.text.trim(),
                  );
                  Navigator.of(context, rootNavigator: true)
                      .pop(); // Close dialog on success
                  setState(() {
                    _user = userCredential.user;
                    error = null;
                    pigeonError = false;
                  });
                  await _createUserInFirestore(_user!);
                  widget.onReload?.call();
                } catch (e) {
                  setState(() {
                    error = 'Registration failed: ${e.toString()}';
                    pigeonError = true;
                  });
                }
              },
              child: const Text('Register'),
            ),
          ],
        ),
      ),
    );
    _dialogShown = false;
  }

  Future<void> _createUserInFirestore(User user) async {
    final userDoc = _firestore.collection('users').doc(user.uid);
    final docSnapshot = await userDoc.get();
    if (!docSnapshot.exists) {
      await userDoc.set({
        'email': user.email,
        'weights': <double>[],
        'createdAt': FieldValue.serverTimestamp(),
        'profileImageUrl': null,
        'progressPhotos': [],
      });
    }
  }

  Future<void> _loadSavedWeights() async {
    if (_user == null) return;
    final doc = await _firestore.collection('users').doc(_user!.uid).get();
    if (doc.exists) {
      final data = doc.data()!;
      List<dynamic> weights = data['weights'] ?? [];
      setState(() {
        _weights = weights.map((w) => (w as num).toDouble()).toList();
        _profileImageUrl = data['profileImageUrl'] as String?;
        _progressPhotos = List<String>.from(data['progressPhotos'] ?? []);
      });
    } else {
      setState(() {
        _weights = [];
        _profileImageUrl = null;
      });
    }
  }

  Future<void> _addWeight(double weight) async {
    if (_user == null) return;
    setState(() {
      _weights.add(weight);
    });
    await _firestore.collection('users').doc(_user!.uid).update({
      'weights': _weights,
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Weight added!')),
    );
  }

  Future<void> _pickAndUploadProfileImage(ImageSource source) async {
    if (_user == null) return;
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 80);
    if (pickedFile == null) return;

    final file = File(pickedFile.path);
    final storageRef = FirebaseStorage.instanceFor(
      bucket: 'gs://project-b9f6b.firebasestorage.app',
    ).ref().child('profile_pics/${_user!.uid}.jpg');
    await storageRef.putFile(file);
    final url = await storageRef.getDownloadURL();

    setState(() {
      _profileImageUrl = url;
    });

    await _firestore
        .collection('users')
        .doc(_user!.uid)
        .update({'profileImageUrl': url});
  }

  Future<void> _captureAndUploadProgressPhoto() async {
    if (_user == null) return;
    final picker = ImagePicker();
    final pickedFile =
        await picker.pickImage(source: ImageSource.camera, imageQuality: 80);
    if (pickedFile == null) return;

    final file = File(pickedFile.path);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final storageRef = FirebaseStorage.instanceFor(
      bucket: 'gs://project-b9f6b.firebasestorage.app',
    ).ref().child('progress_photos/${_user!.uid}/$timestamp.jpg');
    await storageRef.putFile(file);
    final url = await storageRef.getDownloadURL();

    setState(() {
      _progressPhotos.add(url);
    });

    await _firestore.collection('users').doc(_user!.uid).update({
      'progressPhotos': _progressPhotos,
    });
  }

  void _showAddWeightDialog() {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Weight'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Weight',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = controller.text;
              final value = double.tryParse(text);
              if (value != null) {
                _addWeight(value);
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Widget _buildLineChart() {
    if (_weights.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('No data to display')),
      );
    }
    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(
                _weights.length,
                (i) => FlSpot(i.toDouble(), _weights[i]),
              ),
              isCurved: true,
              color: Colors.blue,
              barWidth: 3,
              dotData: FlDotData(show: true),
            ),
          ],
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true),
            ),
          ),
          borderData: FlBorderData(show: true),
          gridData: FlGridData(show: true),
        ),
      ),
    );
  }

  Widget _buildWeightTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Index')),
          DataColumn(label: Text('Weight')),
          DataColumn(label: Text('Delete')),
        ],
        rows: List.generate(
          _weights.length,
          (index) => DataRow(
            cells: [
              DataCell(Text((index + 1).toString())),
              DataCell(Text(_weights[index].toString())),
              DataCell(
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    setState(() {
                      _weights.removeAt(index);
                    });
                    await _firestore.collection('users').doc(_user!.uid).set({
                      'weights': _weights,
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    setState(() {
      _user = null;
      _weights = [];
    });
    widget.onReload?.call();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pop(); // Return to main page
        return false; // Prevent default pop
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.black,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                    builder: (context) =>
                        const MyHomePage(title: 'Muscle Dictionary')),
                (route) => false,
              );
            },
          ),
          title: Text(
            _user != null ? '${_user!.email}' : 'User Weights',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.photo, size: 20, color: Colors.white),
              tooltip: 'View Progress Photos',
              onPressed: _progressPhotos.isNotEmpty
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ProgressPhotosPage(photos: _progressPhotos),
                        ),
                      );
                    }
                  : null,
            ),
            IconButton(
              icon: const Icon(Icons.camera_alt, color: Colors.orange),
              tooltip: 'Add Progress Photo',
              onPressed: _user != null ? _captureAndUploadProgressPhoto : null,
            ),
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              tooltip: 'Reload',
              onPressed: widget.onReload ?? _loadSavedWeights,
            ),
            if (_user != null) ...[
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                onPressed: _signOut,
                tooltip: 'Sign Out',
              ),
            ],
          ],
        ),
        backgroundColor: Colors.orangeAccent,
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Column(
                children: [
                  GestureDetector(
                    onTap: () async {
                      showModalBottomSheet(
                        context: context,
                        builder: (context) => SafeArea(
                          child: Wrap(
                            children: [
                              ListTile(
                                leading: const Icon(Icons.camera_alt),
                                title: const Text('Take Photo'),
                                onTap: () {
                                  Navigator.pop(context);
                                  _pickAndUploadProfileImage(
                                      ImageSource.camera);
                                },
                              ),
                              ListTile(
                                leading: const Icon(Icons.photo_library),
                                title: const Text('Choose from Gallery'),
                                onTap: () {
                                  Navigator.pop(context);
                                  _pickAndUploadProfileImage(
                                      ImageSource.gallery);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    child: CircleAvatar(
                      radius: 48,
                      backgroundImage: _profileImageUrl != null
                          ? NetworkImage(_profileImageUrl!)
                          : null,
                      child: _profileImageUrl == null
                          ? const Icon(Icons.person, size: 48)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
              const SizedBox(height: 16),
              _buildLineChart(),
              const SizedBox(height: 10),
              Expanded(child: _buildWeightTable()),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.bottomRight,
                child: FloatingActionButton(
                  onPressed: _user != null ? _showAddWeightDialog : null,
                  backgroundColor: Colors.orange,
                  child: const Icon(Icons.add),
                  tooltip: 'Add Weight',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class UserPageWrapper extends StatefulWidget {
  const UserPageWrapper({super.key});

  @override
  State<UserPageWrapper> createState() => _UserPageWrapperState();
}

class _UserPageWrapperState extends State<UserPageWrapper> {
  @override
  Widget build(BuildContext context) {
    return UserPage(
      onReload: () {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const UserPageWrapper()),
        );
      },
    );
  }
}

class ProgressPhotosPage extends StatelessWidget {
  final List<String> photos;
  const ProgressPhotosPage({super.key, required this.photos});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Progress Photos',
            style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: photos.isEmpty
          ? const Center(
              child: Text('No progress photos yet.',
                  style: TextStyle(color: Colors.white)))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: photos.length,
              itemBuilder: (context, index) => ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  photos[index],
                  fit: BoxFit.cover,
                ),
              ),
            ),
    );
  }
}
