import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../API/config/api_config.dart';

class AddAssistant extends StatefulWidget {
  final String token;
  final String agentName;

  const AddAssistant({super.key, required this.token, required this.agentName});

  @override
  State<AddAssistant> createState() => _AddAssistantState();
}

class _AddAssistantState extends State<AddAssistant>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  bool isLoading = false;
  List assistants = [];

  // ADD
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // UPDATE
  int? selectedAssistantId;
  final TextEditingController _updateNameController = TextEditingController();
  final TextEditingController _updateUsernameController = TextEditingController();
  final TextEditingController _updateEmailController = TextEditingController();
  final TextEditingController _updatePhoneController = TextEditingController();
  final TextEditingController _updatePasswordController = TextEditingController();

  // final String baseUrl = "http://127.0.0.1:8000/api";
   final String baseUrl = "${ApiConfig.amsApi}";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    fetchAssistants();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A2F35),
        title: Text("Assistants - ${widget.agentName}"),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: "View"),
            Tab(text: "Add"),
            Tab(text: "Update"),
            Tab(text: "Tasks"),
          ],
        ),
      ),

      body: TabBarView(
        controller: _tabController,
        children: [
          //  View card
          ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: assistants.length,
            itemBuilder: (context, index) {
              final assistant = assistants[index];

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: assistant["status"] == true
                        ? Colors.green
                        : Colors.red,
                    child: const Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(assistant["fullname"]),
                  subtitle: Text(assistant["phone"]),
                  trailing: PopupMenuButton(
                    onSelected: (value) {
                      if (value == "toggle") {
                        toggleStatus(assistant["id"]);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: "toggle",
                        child: Text("Activate / Deactivate"),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Add card
          Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: "Full Name",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),

                TextField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: "Username",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),

                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: "Email",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),

                TextField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: "Phone",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),

                TextField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: "Password",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: addAssistant,
                  child: const Text("Add Assistant"),
                ),
              ],
            ),
          ),

          // Update card
          Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(
              children: [
                const Text(
                  "Select Assistant",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                DropdownButtonFormField<int>(
                  value: selectedAssistantId,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: assistants.map<DropdownMenuItem<int>>((assistant) {
                    return DropdownMenuItem<int>(
                      value: assistant["id"],
                      child: Text(assistant["fullname"]),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedAssistantId = value;
                    });

                    final selected = assistants.firstWhere(
                      (item) => item["id"] == value,
                    );

                    _updateNameController.text = selected["fullname"];
                    _updatePhoneController.text = selected["phone"];
                    _updateUsernameController.text = selected["username"];
                    _updateEmailController.text = selected["email"];
                    _updatePasswordController.text = selected["password"];

                  },
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: _updateNameController,
                  decoration: const InputDecoration(
                    labelText: "New Full Name",
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 15),
                 TextField(
                  controller: _updateUsernameController,
                  decoration: const InputDecoration(
                    labelText: "New Username",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                 TextField(
                  controller: _updateEmailController,
                  decoration: const InputDecoration(
                    labelText: "New Email",
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: _updatePhoneController,
                  decoration: const InputDecoration(
                    labelText: "New Phone",
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 20),
                 TextField(
                  controller: _updatePasswordController,
                  decoration: const InputDecoration(
                    labelText: "New Password",
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 15),

                ElevatedButton(
                  onPressed: updateAssistant,
                  child: const Text("Update Assistant"),
                ),
              ],
            ),
          ),

          //  TASK 
          const Center(child: Text("Task Page")),
        ],
      ),
    );
  }

  //  Fetch  assistant
  Future<void> fetchAssistants() async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.amsApi}/assistants"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer ${widget.token}",
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        setState(() {
          assistants = data["data"];
        });
      }
    } catch (e) {
      showMsg("Error: $e");
    }
  }

  // Add assistant
  Future<void> addAssistant() async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/add-assistant"),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer ${widget.token}",
        },
        body: jsonEncode({
          "fullname": _nameController.text,
          "username": _usernameController.text,
          "email": _emailController.text,
          "phone": _phoneController.text,
          "password": _passwordController.text,
        }),
      );

      final data = jsonDecode(response.body);

      showMsg(data["message"]);

      fetchAssistants();
      _tabController.animateTo(0);
    } catch (e) {
      showMsg("Error: $e");
    }
  }

  //  Update assistant
  Future<void> updateAssistant() async {
    if (selectedAssistantId == null) {
      showMsg("Select assistant first");
      return;
    }

    try {
      final response = await http.put(
        Uri.parse("$baseUrl/users/$selectedAssistantId"),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer ${widget.token}",
        },
        body: jsonEncode({
          "fullname": _updateNameController.text,
          'username': _updateUsernameController.text,
          'email': _updateEmailController.text,
          "phone": _updatePhoneController.text,
          "password": _updatePasswordController.text,

        }),
      );

      final data = jsonDecode(response.body);

      showMsg(data["message"]);

      fetchAssistants();
      _tabController.animateTo(0);
    } catch (e) {
      showMsg("Error: $e");
    }
  }

  // Toggle status
  Future<void> toggleStatus(int id) async {
    try {
      final response = await http.patch(
        Uri.parse("$baseUrl/users/$id/status"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer ${widget.token}",
        },
      );

      final data = jsonDecode(response.body);

      showMsg(data["message"]);
      fetchAssistants();
    } catch (e) {
      showMsg("Error: $e");
    }
  }

  // Snackbar message
  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}


// PZUOGUZLJZ26YQ4Z