import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'firebase_default_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from a .env file at project root (hr_agent_flutter_app/.env)
  // Create a .env or set these variables in your environment before running.
  await dotenv.load(fileName: '.env');

  // Initialize Firebase using options from firebase_default_options.dart which reads from env
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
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
  Uint8List? finalImage;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        // Center is a layout widget. It takes a single child and positions it
        // in the middle of the parent.
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Image.asset("assets/image.png", height: 300),

            isLoading
                ? SizedBox(height: 60,width: 60, child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed:  () => uploadAndGenerate(),
                    child: Text("Upload & Generate Image",style: TextStyle(fontSize: 20),),
                  ),

            if (finalImage != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32.0),
                child: Image.memory(finalImage!, height: 300),
              ),
          ],
        ),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }

  void uploadAndGenerate() async {


    setState(() {
      isLoading=true;
    });
    // Convert Image to Base64

    final byteData = await DefaultAssetBundle.of(
      context,
    ).load('assets/image.png');
    final bytes = byteData.buffer.asUint8List();
    final base64Str = base64Encode(bytes);

    try {
      final result = await FirebaseFunctions.instance
          .httpsCallable("imageGeneration")
          .call({"userImage": base64Str});

      final Map response = result.data;
      final String dataUri = response["output"] as String;
      
      // Remove prefix if present
      final String onlyBase64 = dataUri.contains(',')
          ? dataUri.split(',').last
          : dataUri;
      final Uint8List imageBytes = base64Decode(onlyBase64);

      setState(() {
        finalImage = imageBytes;
      });
    } catch (e, stack) {
      print("addPostFrameCallback error \n $e \n $stack");
    }finally{
      setState(() {
        isLoading=false;
      });
    }
  }
}
