import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:stability_image_generation/stability_image_generation.dart';

class ImageGenerationScreen extends StatefulWidget {
  const ImageGenerationScreen({super.key});

  @override
  State<ImageGenerationScreen> createState() => _ImageGenerationScreenState();
}

class _ImageGenerationScreenState extends State<ImageGenerationScreen> {
  // controller for the input field
  // Controls the text inside TextField
  // Without this, you cannot read user input
  final TextEditingController _queryController = TextEditingController();
  //  AI client instance
  // Creates an object to communicate with Stability AI
  // Instances of StabilityAI for image generation
  // This object: // Sends prompt // Receives image bytes
  // Created once → reused → efficient
  final StabilityAI _ai = StabilityAI();
  // Authentication key // Without this → API rejects request
  // Kept as final because it never changes
  // API key for the AI Service
  final String apiKey = "sk-OpQVH7MeHbBp49ADBXtCWJUrBMACW2k2KUvOONJju38u1wyi"; // add your key
  // Controls how the image looks // Passed to AI request
  // Fixed style → predictable output
  // Set the style for the generated image
  final ImageAIStyle imageAIStyle = ImageAIStyle.digitalPainting;
  // Flag to check if images have been generated
  bool isItems = false;
  // Holds one async operation
  // Nullable because initially there is no image
  Future<Uint8List>? _imageFuture; // ✅ STORE FUTURE
  // Function to generate an image based on the input query
  // ✅ Correct generate function
  Future<Uint8List> _generate(String query) async {
    // Async function // Returns image bytes
    // Network request is slow → async needed
    if (query.trim().isEmpty) {
      // Validates input // Prevents: // API errors
      // Wasted calls // Bad UX
      throw Exception("Prompt cannot be empty");
    }

    // Calls AI API // await pauses execution
    // Dart must wait for response // No blocking UI thread
    final Uint8List image = await _ai.generateImage(
      // Request payload  // Each parameter defines:
      // WHAT to generate // WHO is requesting // HOW it should look
      prompt: query,
      apiKey: apiKey,
      imageAIStyle: imageAIStyle,
    );
    // Returns raw image bytes  // UI later uses Image.memory(...)
    return image;
  }
  //Called when button is pressed // Creates ONE Future
  // WHY THIS IS PERFECT
  // _generate() runs once // UI rebuilds // FutureBuilder listens
  // ⚠️ Golden Rule
  // ❌ Never call async functions inside build() // You avoided that correctly.
  // ✅ Trigger generation ONCE
  void generateImage() {
    setState(() {
      _imageFuture = _generate(_queryController.text);
    });
  }
  // Prevents memory leaks
  // TextController holds native resources
  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.lightGreen[200],
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Text To Image",
              style: TextStyle(fontSize: 30),
            ),

            Container(
              width: double.infinity,
              height: 55,
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.white,
              ),
              child: TextField(
                controller: _queryController,
                decoration: const InputDecoration(
                  hintText: "Enter your Prompt",
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.only(left: 15, top: 5),
                ),
              ),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.lightGreen
              ),
              // User taps  // generateImage() runs
              // _imageFuture gets value // UI rebuilds
              onPressed: generateImage,

              child: const Text("Generate Image",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black
              )),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.all(20),
              // WHAT // Checks if image generation has started
              // WHY // Controls which UI to show
              // imagefuture is var used inside generateimage func
              child: _imageFuture == null
                  ? const Center(
                child: Text(
                  "No image generated yet",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              )
              // ✅ Image requested → FutureBuilder
              // WHAT // Listens to Future state
              // WHY // Handles // Loading // Success // Error
                  : FutureBuilder<Uint8List>(
                future: _imageFuture,
                // WHAT is snapshot?
                // snapshot is a box that contains:
                // Is the future still running?
                // Did it fail? // Did it succeed? // What data came back?
                builder: (context, snapshot) {
                  // When does this happen?
                  // API call is running
                  // Image not received yet
                  // “Please wait, image is being generated”
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    // connectionState tells you WHAT STAGE your Future is in right now
                    // ConnectionState is an enum (fixed set of values).
                    // ConnectionState.none // No Future is connected yet
                    // ConnectionState.waiting  // Future is RUNNING
                    // ConnectionState.active // Future/Stream is sending intermediate data
                    // ConnectionState.done // Future finished
                    return const CircularProgressIndicator();
                    // What is snapshot.hasError?
                    // “Did something go wrong while running the Future?”
                    // hasError == true?
                    // Internet failed // API key invalid // Exception thrown // Timeout
                  } else if (snapshot.hasError) {
                    return Text("Error: ${snapshot.error}");
                    //  What is snapshot.hasData?
                    // “Did the Future finish successfully and return data?”
                    // hasData == true?
                    // Future is DONE // No error occurred // Data is not null
                    // hasData == false?
                    // Still loading // OR error occurred // OR Future returned null
                  } else if (snapshot.hasData) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      // What is snapshot.data?
                      // “The actual result returned by the Future”
                      // WHY is snapshot.data nullable?
                      // Because: // Data might NOT exist yet // Or Future failed
                      child: Image.memory(snapshot.data!),
                      // What does snapshot.data! mean?
                      // The ! is called the null-assertion operator.
                      // “I PROMISE this is NOT null”
                      // Why is ! needed? // Because Dart is null-safe.
                      // You told Dart: // snapshot.data // maybe null // But you already checked:
                      // if (snapshot.hasData)
                      // So logically: // snapshot.data != null
                      // Hence you tell Dart: // snapshot.data!
                    );
                  } else {
                    return Container();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// REAL-LIFE EXAMPLE (Food Order 🍕)
// Situation →	snapshot state
// Order placed	→ waiting
// Pizza arrived →	hasData = true
// Restaurant closed →	hasError = true
// You didn’t order →	data = null
// 🧠 Visual mental model
// snapshot
//  ├── connectionState
//  ├── hasData  → bool
//  ├── data     → actual result
//  ├── hasError → bool
//  └── error    → error details
//
// ⭐ ONE-LINE MEANINGS (MEMORIZE)
// Expression	Meaning
// snapshot.hasData	→ Success
// snapshot.hasError →	Failure
// snapshot.data →	Result
// snapshot.data! →	Result (guaranteed non-null)
// 🔑 GOLDEN RULE
// ❌ Never use snapshot.data! without checking hasData
// ✅ Always check hasError and hasData first
