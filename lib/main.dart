import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:aphone/addContact.dart';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aphone',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
         
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const MyHomePage(title: 'Aphone'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

   

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
TextEditingController _searchController = TextEditingController();
List<Contact> _contacts = [];
List<Contact> _filteredContacts = [];
bool _isSearching = false;
@override
void initState() {
  super.initState();
  loadContacts();
}

Future<void> loadContacts() async {
  
 if (await FlutterContacts.requestPermission()) {
    _contacts = await FlutterContacts.getContacts(
      withProperties: true,
      withPhoto: true,
    );

    _filteredContacts = _contacts; // show all initially
    setState(() {});
  }
}
void _filterContacts(String query) {
  final q = query.toLowerCase();

  setState(() {
    _filteredContacts = _contacts.where((c) {
      final name = c.displayName?.toLowerCase() ?? "";
      final number = c.phones.isNotEmpty ? c.phones.first.number : "";
      return name.contains(q) || number.contains(q);
    }).toList();
  });
}


void _callNumber(String number) async {
  final Uri url = Uri(scheme: 'tel', path: number);

  if (await canLaunchUrl(url)) {
    await launchUrl(url);
  } else {
    print("Cannot launch call");
  }
}

// Future<void> _getPermissionAndLoadContacts() async {
//   var status = await Permission.contacts.request();

//   if (status.isGranted) {
//     // Load contacts
//     Iterable<Contact> contacts = await ContactsService.getContacts();
//     setState(() {
//       _contacts = contacts.toList();
//     });
//   }
// }
  @override
  Widget build(BuildContext context) {
     
    return Scaffold(
      appBar: AppBar(
  title: const Text("Contacts"),
  // _isSearching
  //     ? TextField(
  //         controller: _searchController,
  //         autofocus: true,
  //         decoration: const InputDecoration(
  //           hintText: "Search contacts...",
  //           border: InputBorder.none,
  //         ),
  //         onChanged: _filterContacts,
  //       ),
      // : const Text("Contacts"),
actions: [
  IconButton(
    icon : Icon(_isSearching ? Icons.close : Icons.search),
    onPressed: (){
      setState((){
        if(_isSearching){
          _searchController.clear();
          _filteredContacts = _contacts;
        }
        _isSearching = !_isSearching;
      });
    }
  )
],
  // actions: [
  //   IconButton(
  //     icon: Icon(_isSearching ? Icons.close : Icons.search),
  //     onPressed: () {
  //       setState(() {
  //         if (_isSearching) {
  //           // close search
  //           _searchController.clear();
  //           _filteredContacts = _contacts;
  //         }
  //         _isSearching = !_isSearching;
  //       });
  //     },
  //   ),
  // ],
),

      body:Column(
      children: [
        // SEARCH BAR
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: _isSearching ? TextField(
            controller:_searchController,
            decoration:InputDecoration(
              hintText:"Search contacts",
              prefixIcon:Icon(Icons.search),
              border:OutlineInputBorder(
                borderRadius:BorderRadius.circular(10),
              ),
            ),
            onChanged:_filterContacts,
          ) : null
          
        ),

        Expanded(
          child: ListView.builder(
        itemCount: _filteredContacts.length,
        itemBuilder: (context, index) {
          var c = _filteredContacts[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundImage: (c.photo != null)
            ? MemoryImage(c.photo!)           // show contact photo
            : null,
        child: (c.photo == null)
            ? Text((c.displayName ?? "?").substring(0, 1).toUpperCase())
            : null,
      ),
            title: Text(c.displayName ?? ""),
           subtitle: Text(
              c.phones.isNotEmpty ? c.phones.first.number : "No phone",
            ),
            onTap:(){
              if(c.phones.isNotEmpty){
               _callNumber(c.phones.first.number);
              }
            },
          );
        },
      ),
    ),
       
      ],),
      floatingActionButton: FloatingActionButton(
        onPressed:(){
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context)=> AddContact()),
          );
          
       loadContacts();
        } ,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      
      )
    );
  }
}
