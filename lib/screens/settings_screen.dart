import 'package:flutter/material.dart';
import '../services/user_session.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>{

  String name = UserSession.userName ?? "User";
  String userId = UserSession.userId ?? "ID-001";

  String email = "Not provided";
  String bio = "";
  String phone = "";
  String location = "";

  /// 🔥 DEFAULT AVATARS
  List<Color> avatarColors = [
    Colors.deepPurple,
    Colors.blue,
    Colors.orange,
    Colors.green,
    Colors.red,
  ];

  int selectedAvatar = 0;

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 300), (){
      if(bio.isEmpty || phone.isEmpty || location.isEmpty){
        openEditProfile();
      }
    });
  }

  void logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: ()=> Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: (){
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => LoginScreen()),
                (route) => false,
              );
            },
            child: const Text("Logout"),
          )
        ],
      ),
    );
  }

  /// 🔥 ADVANCED EDIT PROFILE
  void openEditProfile(){

    TextEditingController nameCtrl = TextEditingController(text: name);
    TextEditingController emailCtrl = TextEditingController(text: email);
    TextEditingController bioCtrl = TextEditingController(text: bio);
    TextEditingController phoneCtrl = TextEditingController(text: phone);
    TextEditingController locationCtrl = TextEditingController(text: location);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))
      ),

      builder: (_){
        return Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              left: 16,right: 16,top: 20
          ),

          child: SingleChildScrollView(
            child: Column(
              children: [

                const Text("Edit Profile",
                    style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold)),

                const SizedBox(height: 15),

                /// 🔥 AVATAR SELECTION
                SizedBox(
                  height: 60,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: avatarColors.length,
                    itemBuilder: (_,i){
                      return GestureDetector(
                        onTap: ()=> setState(()=> selectedAvatar = i),
                        child: Container(
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: selectedAvatar == i
                                    ? Colors.black
                                    : Colors.transparent,
                                width: 2),
                          ),
                          child: CircleAvatar(
                            backgroundColor: avatarColors[i],
                            child: Text(
                              name.isNotEmpty ? name[0] : "U",
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 15),

                _input(nameCtrl, "Name", Icons.person),
                _input(emailCtrl, "Email", Icons.email),
                _input(bioCtrl, "Bio", Icons.info),
                _input(phoneCtrl, "Phone", Icons.phone),
                _input(locationCtrl, "Location", Icons.location_on),

                const SizedBox(height: 15),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: (){
                      setState(() {
                        name = nameCtrl.text;
                        email = emailCtrl.text;
                        bio = bioCtrl.text;
                        phone = phoneCtrl.text;
                        location = locationCtrl.text;
                      });
                      Navigator.pop(context);
                    },
                    child: const Text("Save Changes",
                        style: TextStyle(color: Colors.white)),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _input(TextEditingController c, String hint, IconData icon){
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          hintText: hint,
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context){

    return Scaffold(
      backgroundColor: const Color(0xfff4f6fa),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text("Settings",
            style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: Column(
        children: [

          const SizedBox(height: 15),

          /// 🔥 PREMIUM PROFILE CARD
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(18),

            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xff667eea), Color(0xff764ba2)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),

            child: Row(
              children: [

                Stack(
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: avatarColors[selectedAvatar],
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : "U",
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold),
                      ),
                    ),

                    const Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 10,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.edit,size: 12),
                      ),
                    )
                  ],
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text(name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),

                      Text(email,
                          style: const TextStyle(color: Colors.white70)),

                      Text("ID: $userId",
                          style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 12)),
                    ],
                  ),
                ),

                IconButton(
                  icon: const Icon(Icons.edit,color: Colors.white),
                  onPressed: openEditProfile,
                )
              ],
            ),
          ),

          const SizedBox(height: 20),

          /// 🔥 INFO CARD
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                _infoRow(Icons.info, bio.isEmpty ? "Add bio" : bio),
                _infoRow(Icons.phone, phone.isEmpty ? "Add phone" : phone),
                _infoRow(Icons.location_on,
                    location.isEmpty ? "Add location" : location),
              ],
            ),
          ),

          const SizedBox(height: 20),

          /// SETTINGS
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [

                _tile(Icons.person, "Edit Profile", Colors.blue, openEditProfile),
                _tile(Icons.lock, "Privacy", Colors.orange, (){}),
                _tile(Icons.language, "Language", Colors.green, (){}),

                const SizedBox(height: 10),

                _tile(Icons.logout, "Logout", Colors.red,
                        ()=> logout(context)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text){
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon,size: 18,color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(child: Text(text))
        ],
      ),
    );
  }

  Widget _tile(IconData icon, String title, Color color, VoidCallback onTap){
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(.2),
          child: Icon(icon,color: color),
        ),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios,size: 16),
        onTap: onTap,
      ),
    );
  }
}