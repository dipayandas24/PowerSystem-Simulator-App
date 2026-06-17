import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';

class DevelopersInfoPage extends StatelessWidget {
  const DevelopersInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.canvasWhite,
      appBar: AppBar(
        title: const Text('Development Team'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),

          Center(
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                children: [
                  TextSpan(
                    text: 'Vidyutik ',
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  TextSpan(
                    text: 'Urja ',
                    style: TextStyle(
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                  TextSpan(
                    text: 'Prabaha',
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 6),

          Center(
            child: Text(
              '<<Prabahasim>>',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.secondaryColor,
              ),
            ),
          ),

          const SizedBox(height: 10),

          const Center(
            child: Text(
              'An Indigenous Application for Power System Analysis',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: Colors.black54,
              ),
            ),
          ),

          const SizedBox(height: 28),

          const _SectionTitle(
            title: 'Developer',
          ),

          const SizedBox(height: 12),

          const _DeveloperCard(
            name: 'Dipayan Das',
            designation: 'B.Tech EE \'26, NIT Durgapur',
            email: 'dipayan0320@gmail.com',
            linkedin: 'https://www.linkedin.com/in/dipayan-das-6a7b4b265/',
            github: 'https://www.github.com/dipayandas24',
            description:
                'Dipayan Das is a B.Tech.  in Electrical Engineering (2026) at NIT Durgapur and the developer of the Android application of "Vidyutik Urja Prabaha," with its application architecture.  This work significantly bridges circuital engineering into an offline, ready-to-use mobile application. He is also proficient in open-source development, web/app development, blockchain technology, and DevOps.',
          ),

          const SizedBox(height: 24),

          const _SectionTitle(
            title: 'Desktop Version Developer',
          ),

          const SizedBox(height: 12),

          const _DeveloperCard(
            name: 'Soumyadip Pal',
            designation: 'MTech EE Power Systems \'26, NIT Durgapur',
            email: 'sid2002.ee.ps@gmail.com',
            linkedin: '',
            github: 'https://github.com/SoumyadipPal26',
            description:
                'Soumyadip Pal is an M.Tech. student in Electrical Engineering (Power Systems) at NIT Durgapur, with a B.Tech. from Asansol Engineering College (2024). With strong expertise in electrical engineering concepts, circuit design, and programming, he is the developer of the desktop version of "Vidyutik Urja Prabaha," a software designed to serve academia and industries in the power systems domain.',
          ),

          const SizedBox(height: 28),

          const _SectionTitle(
            title: 'Project Lead',
          ),

          const SizedBox(height: 12),

          const _DeveloperCard(
            name: 'Dr. Santanu Paul',
            designation: 'PhD, Assistant Professor, Dept of EE, NIT Durgapur',
            email: 'pravahasim@gmail.com',
            linkedin: '',
            github: '',
            description:
                'Dr. Santanu Paul is an Assistant Professor in the Department of Electrical Engineering at NIT Durgapur, specializing in RE-integrated power system analysis and operation. He holds a Ph.D. from IIT Bombay (2020) and is the main ideator of "Vidyutik Urja Prabaha," an indigenous, cost-effective power system simulation software designed for stakeholders in the power sector.',
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Divider(
            color: AppTheme.secondaryColor,
            thickness: 1.2,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: AppTheme.secondaryColor,
            ),
          ),
        ),
        Expanded(
          child: Divider(
            color: AppTheme.secondaryColor,
            thickness: 1.2,
          ),
        ),
      ],
    );
  }
}

class _DeveloperCard extends StatelessWidget {
  final String name;
  final String designation;
  final String email;
  final String linkedin;
  final String github;
  final String description;

  const _DeveloperCard({
    required this.name,
    required this.designation,
    required this.email,
    required this.linkedin,
    required this.github,
    required this.description,
  });

  Future<void> _launchURL(String url) async {
    try {
      final Uri uri = Uri.parse(url);
      if (!await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      )) {
        debugPrint('Could not launch $url');
      }
    } catch (e) {
      debugPrint('Error launching URL: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: AppTheme.secondaryColor.withOpacity(0.25),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              designation,
              style: TextStyle(
                color: AppTheme.secondaryColor,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              description,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 18),
            // Email with mailto
            GestureDetector(
              onTap: () => _launchURL('mailto:$email'),
              child: Row(
                children: [
                  Icon(
                    Icons.email_outlined,
                    size: 18,
                    color: AppTheme.secondaryColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      email,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.secondaryColor,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // Social Links
            Row(
              children: [
                // LinkedIn - Show only if not empty
                if (linkedin.isNotEmpty)
                  Tooltip(
                    message: 'LinkedIn',
                    child: IconButton(
                      onPressed: () => _launchURL(linkedin),
                      icon: FaIcon(
                        FontAwesomeIcons.linkedin,
                        color: AppTheme.secondaryColor,
                        size: 20,
                      ),
                    ),
                  ),
                // GitHub - Show only if not empty
                if (github.isNotEmpty)
                  Tooltip(
                    message: 'GitHub',
                    child: IconButton(
                      onPressed: () => _launchURL(github),
                      icon: FaIcon(
                        FontAwesomeIcons.github,
                        color: AppTheme.secondaryColor,
                        size: 20,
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