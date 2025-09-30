import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MyApp());
}

//stateful dynamic. performance costly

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
      home: Center(
        child: SizedBox(
          width: 380,
          height: 650,
          child: const MyHomePage(title: 'Flutter Demo Home Page'),
        ),
      ),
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
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Section: 50% of screen height
            SizedBox(
              height: screenHeight * 0.5,
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  // Background (green + white split)
                  Column(
                    children: [
                      Container(
                        height: screenHeight * 0.35,
                        width: double.infinity,
                        color: const Color.fromARGB(255, 12, 41, 19),
                        child: Column(
                          children: [
                            const SizedBox(height: 28),
                            Align(
                              alignment: Alignment.topCenter,
                              child: Image.asset(
                                'assets/images/iut.png',
                                width: 80,
                                height: 80,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'ISLAMIC UNIVERSITY OF TECHNOLOGY',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: screenHeight * 0.15,
                        width: double.infinity,
                        color: Colors.white,
                      ),
                    ],
                  ),

                  // Positioned Student Image (overlapping junction)
                  Positioned(
                    top: screenHeight * 0.35 - 80,
                    child: Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color.fromARGB(255, 12, 41, 19),
                          width: 7,
                        ),
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(0),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(0),
                        child: Image.asset(
                          'assets/images/pic.jpg',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Middle Section: Info Block Centered, Content Left-Aligned
            Center(
              child: Container(
                width: 200, // or use MediaQuery.of(context).size.width * 0.85
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                      CrossAxisAlignment.start, // content left-aligned
                  children: [
                    const SizedBox(height: 0),

                    const Row(
                      children: [
                        Icon(
                          Icons.vpn_key,
                          size: 18,
                          color: Color.fromARGB(255, 12, 41, 19),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Student ID',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.only(
                        left: 9,
                        right: 25,
                        top: 4,
                        bottom: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Color.fromARGB(255, 12, 41, 19),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Blue circle
                          Container(
                            width: 14,
                            height: 14,
                            decoration: const BoxDecoration(
                              color: Color(0xFF157FD6),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(
                            width: 8,
                          ), // Space between circle and text
                          const Text(
                            '210041207',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Row(
                      children: [
                        Icon(
                          Icons.account_circle_sharp,
                          size: 18,
                          color: Color.fromARGB(255, 12, 41, 19),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Student Name',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'NUSRAT JAHAN BEG',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        letterSpacing: -0.8,
                      ),
                      textAlign: TextAlign.start,
                    ),

                    const SizedBox(height: 12),

                    const Row(
                      children: [
                        Icon(
                          Icons.school,
                          size: 18,
                          color: Color.fromARGB(255, 12, 41, 19),
                        ),
                        SizedBox(width: 8),
                        const Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Program ',
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              TextSpan(
                                text: 'B.Sc. in CSE',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    const Row(
                      children: [
                        CircleAvatar(
                          radius: 8, // Adjust size of the circle
                          backgroundColor: Color.fromARGB(
                            255,
                            12,
                            41,
                            19,
                          ), // Circle fill color
                          child: Icon(
                            Icons.group,
                            size: 10, // Icon size inside the circle
                            color: Colors.white, // Icon color
                          ),
                        ),
                        SizedBox(width: 8),
                        const Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Department ',
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              TextSpan(
                                text: 'CSE',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    const Row(
                      children: [
                        Icon(
                          Icons.location_on_sharp,
                          size: 18,
                          color: Color.fromARGB(255, 12, 41, 19),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Bangladesh',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20), // extra bottom space before footer
            // Bottom Footer
            Container(
              height: 45,
              width: double.infinity,
              color: const Color.fromARGB(255, 12, 41, 19),
              alignment: Alignment.center,
              child: const Text(
                'A subsidiary organ of OIC',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
