import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../transaction/transation_menu_page.dart';
import '../../transaction/network_transaction_history_page.dart';
import '../../../API/config/api_config.dart';

class NetworkPage extends StatefulWidget {
  final String token;

  const NetworkPage({super.key, required this.token});

  @override
  State<NetworkPage> createState() => _NetworkPageState();
}

class _NetworkPageState extends State<NetworkPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // local backend
  // final String baseUrl = "${ApiConfig.amsApi}";

  // simulation api
  final String simulationUrl = "${ApiConfig.simulationApi}/verify-agent-account";

  bool loading = false;
  bool verifying = false;
  bool saving = false;

  List networkAccounts = [];

  int? selectedId;

  Map<String, dynamic>? verifiedData;

  // form controllers
  final TextEditingController agentCodeController = TextEditingController();

  final TextEditingController networkNameController = TextEditingController();

  final TextEditingController floatController = TextEditingController();

  final TextEditingController phoneController = TextEditingController();

  final TextEditingController accountNameController = TextEditingController();

  final TextEditingController agentAccountPsswd = TextEditingController();

  // send to simulated automatically add security
  String nationalId = "";
  String businessLicense = "";
  String tinNumber = "";

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);

    getNetworks();
    loadAgentProfile();
  }

  @override
  void dispose() {
    _tabController.dispose();

    agentCodeController.dispose();
    networkNameController.dispose();
    floatController.dispose();
    phoneController.dispose();
    accountNameController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0A2F35),

        title: const Text(
          "Network Management",
          style: TextStyle(color: Colors.white),
        ),

        iconTheme: const IconThemeData(color: Colors.white),

        bottom: TabBar(
          controller: _tabController,

          labelColor: Colors.white,

          indicatorColor: Colors.orange,

          tabs: const [
            Tab(text: "View"),
            Tab(text: "Add"),
            // Tab(text: "Update"),
          ],
        ),
      ),

      body: TabBarView(
        controller: _tabController,

        children: [
          // view accounts
          buildViewSection(),

          // add account
          buildAddSection(),

          // update section
          buildUpdateSection(),
        ],
      ),
    );
  }

  // view tab
  Widget buildViewSection() {
    if (networkAccounts.isEmpty) {
      return const Center(child: Text("No network accounts available"));
    }
    return RefreshIndicator(
      onRefresh: getNetworks,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          buildSummary(),

          const SizedBox(height: 20),

          buildSearch(),

          const SizedBox(height: 20),

          ...networkAccounts.map((item) {
            return buildNetworkCard(item);
          }).toList(),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // add tab
  Widget buildAddSection() {
    return Padding(
      padding: const EdgeInsets.all(20),

      child: ListView(
        children: [
          Container(
            padding: const EdgeInsets.all(20),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  "Verify Agent Account",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 20),

                buildField(agentCodeController, "Agent Code", Icons.qr_code),
                const SizedBox(height: 20),
                buildField(
                  agentAccountPsswd,
                  "Agent Account Password",
                  Icons.lock,
                  obscure: true,
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 50,

                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A2F35),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),

                    onPressed: verifying ? null : verifyAccount,

                    icon: const Icon(Icons.search),

                    label: verifying
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Verify Account"),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          verifiedData == null
              ? const SizedBox()
              : Container(
                  padding: const EdgeInsets.all(20),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Row(
                        children: const [
                          Icon(Icons.check_circle, color: Colors.green),

                          SizedBox(width: 10),

                          Text(
                            "Verified Information",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      infoRow(
                        "Account Name",
                        verifiedData!['account_name']?.toString() ?? '',
                      ),

                      infoRow(
                        "Service Brand",
                        verifiedData!['service_brand']?.toString() ?? '',
                      ),

                      infoRow(
                        "Phone",
                        verifiedData!['phone']?.toString() ?? '',
                      ),

                      infoRow(
                        "Network",
                        verifiedData!['network_name']?.toString() ?? '',
                      ),

                      infoRow(
                        "Float",
                        verifiedData!['float_balance']?.toString() ?? '0',
                      ),

                      infoRow(
                        "Agent Code",
                        verifiedData!['agent_code']?.toString() ?? '',
                      ),

                      const SizedBox(height: 25),

                      SizedBox(
                        width: double.infinity,
                        height: 50,

                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),

                          onPressed: saving ? null : saveAccount,

                          icon: const Icon(Icons.save),

                          label: saving
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text("Save Account"),
                        ),
                      ),
                    ],
                  ),
                ),
        ],
      ),
    );
  }

  // update tab
  Widget buildUpdateSection() {
    return Padding(
      padding: const EdgeInsets.all(20),

      child: ListView(
        children: [
          DropdownButtonFormField<int>(
            value: selectedId,

            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),

            items: networkAccounts.map<DropdownMenuItem<int>>((item) {
              return DropdownMenuItem<int>(
                value: item["id"],
                child: Text(item["network_name"]?.toString() ?? ""),
              );
            }).toList(),

            onChanged: (value) {
              setState(() {
                selectedId = value;
              });

              final selected = networkAccounts.firstWhere(
                (item) => item["id"] == value,
              );

              networkNameController.text =
                  selected["network_name"]?.toString() ?? "";

              accountNameController.text =
                  selected["service_brand"]?.toString() ?? "";

              phoneController.text =
                  selected["registered_phone"]?.toString() ?? "";

              floatController.text =
                  selected["current_float_balance"]?.toString() ?? "";

              agentCodeController.text =
                  selected["agent_code"]?.toString() ?? "";
            },
          ),

          const SizedBox(height: 20),

          buildField(networkNameController, "Network Name", Icons.network_cell),

          const SizedBox(height: 15),

          buildField(accountNameController, "Account Name", Icons.person),

          const SizedBox(height: 15),

          buildField(phoneController, "Phone", Icons.phone),

          const SizedBox(height: 15),

          buildField(floatController, "Float", Icons.money),

          const SizedBox(height: 15),

          buildField(agentCodeController, "Agent Code", Icons.qr_code),

          const SizedBox(height: 25),

          SizedBox(
            width: double.infinity,
            height: 50,

            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),

              onPressed: updateNetwork,

              child: const Text("Update Network"),
            ),
          ),
        ],
      ),
    );
  }

  // reusable field
  Widget buildField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,

      obscureText: obscure,

      decoration: InputDecoration(
        labelText: label,

        prefixIcon: Icon(icon),

        filled: true,
        fillColor: Colors.white,

        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // small info row
  Widget infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: Row(
        children: [
          Expanded(
            flex: 3,

            child: Text(
              "$title :",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          Expanded(flex: 4, child: Text(value)),
        ],
      ),
    );
  }

  // get saved accounts
  Future<void> getNetworks() async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.amsApi}/networks"),

        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer ${widget.token}",
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        setState(() {
          networkAccounts = data["data"];
        });
      }
    } catch (e) {
      showMessage(e.toString());
    }
  }

  // get agent profile for add security to verify agent account to the simulation API
  Future<void> loadAgentProfile() async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.amsApi}/agent-profile"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer ${widget.token}",
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        setState(() {
          nationalId = data["national_id"] ?? "";
          businessLicense = data["business_license"] ?? "";
          tinNumber = data["tin_number"] ?? "";

        });
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  // verify account from simulation
  Future<void> verifyAccount() async {
    if (agentCodeController.text.isEmpty) {
      showMessage("Enter agent code");

      return;
    }
    if (agentAccountPsswd.text.isEmpty) {
      showMessage("Enter agent account password");

      return;
    }

    setState(() {
      verifying = true;
      verifiedData = null;
    });

    try {
      final response = await http.post(
        Uri.parse(simulationUrl),

        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },

        body: jsonEncode({
          "agent_code": agentCodeController.text.trim(),
          "agent_account_password": agentAccountPsswd.text.trim(),
          "national_id": nationalId,
          "business_license": businessLicense,
          "tin_number": tinNumber,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == true) {
        setState(() {
          verifiedData = data["data"];
        });

        showMessage("Verification success");
      } else {
        showMessage(data["message"] ?? "Account not found");
      }
    } catch (e) {
      showMessage("Verification failed");
    } finally {
      setState(() {
        verifying = false;
      });
    }
  }

  // save account to local database
  Future<void> saveAccount() async {
    if (verifiedData == null) {
      showMessage("Verify account first");

      return;
    }

    setState(() {
      saving = true;
    });

    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.amsApi}/store-network-account"),

        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer ${widget.token}",
        },

        body: jsonEncode({
          "agent_code": verifiedData!['agent_code']?.toString() ?? "",

          "network_name": verifiedData!['network_name']?.toString() ?? "",

          "network_account_name":
              verifiedData!['account_name']?.toString() ?? "",

          "registered_phone": verifiedData!['phone']?.toString() ?? "",

          "current_float_balance":
              verifiedData!['float_balance']?.toString() ?? "0",
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        showMessage(data["message"] ?? "Saved successfully");

        verifiedData = null;

        agentCodeController.clear();

        getNetworks();

        _tabController.animateTo(0);
      } else {
        showMessage(data["message"] ?? "Saving failed");
      }
    } catch (e) {
      showMessage("Saving failed");
    } finally {
      setState(() {
        saving = false;
      });
    }
  }

  // update account
  Future<void> updateNetwork() async {
    if (selectedId == null) {
      showMessage("Select account");

      return;
    }

    try {
      final response = await http.put(
        Uri.parse("${ApiConfig.amsApi}/networks/$selectedId"),

        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer ${widget.token}",
        },

        body: jsonEncode({
          "network_name": networkNameController.text,

          "network_account_name": accountNameController.text,

          "registered_phone": phoneController.text,

          "current_float_balance": floatController.text,

          "agent_code": agentCodeController.text,
        }),
      );

      final data = jsonDecode(response.body);

      showMessage(data["message"] ?? "Updated successfully");

      getNetworks();

      _tabController.animateTo(0);
    } catch (e) {
      showMessage("Update failed");
    }
  }

  // snackbar helper
  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget buildSummary() {
    double totalFloat = 0;

    for (var item in networkAccounts) {
      totalFloat +=
          double.tryParse(item["current_float_balance"].toString()) ?? 0;
    }

    return Row(
      children: [
        Expanded(
          child: summaryCard(
            "Networks",

            networkAccounts.length.toString(),

            Icons.wifi,

            Colors.blue,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: summaryCard(
            "Float",

            "TZS ${totalFloat.toStringAsFixed(0)}",

            Icons.account_balance_wallet,

            Colors.green,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: summaryCard(
            "Active",

            networkAccounts.length.toString(),

            Icons.check_circle,

            Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget summaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(18),

        boxShadow: [
          BoxShadow(
            color: Colors.black12,

            blurRadius: 10,

            offset: Offset(0, 4),
          ),
        ],
      ),

      child: Column(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(.15),

            child: Icon(icon, color: color),
          ),

          const SizedBox(height: 10),

          Text(
            value,

            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 5),

          Text(title, style: TextStyle(color: Colors.grey.shade700)),
        ],
      ),
    );
  }

  Widget buildSearch() {
    return TextField(
      decoration: InputDecoration(
        hintText: "Search network...",

        prefixIcon: const Icon(Icons.search),

        filled: true,

        fillColor: Colors.white,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),

          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget buildNetworkCard(Map<String, dynamic> item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 18),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

      elevation: 3,

      child: Padding(
        padding: const EdgeInsets.all(18),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,

                  backgroundColor: Colors.green.shade100,

                  child: const Icon(Icons.wifi, color: Colors.green),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        item["network_name"],

                        style: const TextStyle(
                          fontWeight: FontWeight.bold,

                          fontSize: 18,
                        ),
                      ),

                      Text(
                        item["service_brand"] ?? "",

                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,

                    vertical: 5,
                  ),

                  decoration: BoxDecoration(
                    color: Colors.green,

                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: const Text(
                    "ACTIVE",

                    style: TextStyle(
                      color: Colors.white,

                      fontWeight: FontWeight.bold,

                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            infoRow("Agent Code", item["agent_code"]?.toString() ?? ""),
            infoRow("Service Brand", item["service_brand"]?.toString() ?? ""),
            infoRow("Phone", item["registered_phone"]?.toString() ?? ""),

            infoRow("Float", "TZS ${item["current_float_balance"] ?? 0}"),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,

                        MaterialPageRoute(
                          builder: (_) => TransactionMenuPage(
                            token: widget.token,

                            account: item,
                          ),
                        ),
                      );
                    },

                    icon: const Icon(Icons.send),

                    label: const Text("Transaction"),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,

                      foregroundColor: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,

                        MaterialPageRoute(
                          builder: (_) => NetworkTransactionHistoryPage(
                            token: widget.token,

                            networkAccountId: item["id"],

                            networkName: item["network_name"]?.toString() ?? "",
                          ),
                        ),
                      );
                    },

                    icon: const Icon(Icons.history),

                    label: const Text("History"),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff0A2F35),

                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
