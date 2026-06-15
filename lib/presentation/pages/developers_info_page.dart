import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:url_launcher/url_launcher.dart';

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
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(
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
            description:
                'Responsible for application architecture, simulation engine integration and software development.',
          ),

          const SizedBox(height: 24),

          const _SectionTitle(
            title: 'Desktop Version Developer',
          ),

          const SizedBox(height: 12),

          const _DeveloperCard(
            name: 'Developer Two',
            designation: 'Power Systems Engineer',
            email: 'developer2@example.com',
            description:
                'Responsible for load flow studies, fault analysis, contingency analysis and validation workflows.',
          ),

          const SizedBox(height: 28),

          const _SectionTitle(
            title: 'Project Mentor',
          ),

          const SizedBox(height: 12),

          const _DeveloperCard(
            name: 'Developer Three',
            designation: 'Faculty Mentor',
            email: 'mentor@example.com',
            description:
                'Provided technical guidance, domain expertise and continuous mentorship throughout the project lifecycle.',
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
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
          ),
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
  final String description;

  const _DeveloperCard({
    required this.name,
    required this.designation,
    required this.email,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: AppTheme.secondaryColor.withOpacity(
            0.25,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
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

            Row(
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
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                IconButton(
                  tooltip: 'LinkedIn',
                  onPressed: () {
                    // TODO
                  },
                  icon: Icon(
                    Icons.business,
                    color:
                        AppTheme.secondaryColor,
                  ),
                ),

                IconButton(
                  tooltip: 'GitHub',
                  onPressed: () {
                    // TODO
                  },
                  icon: Icon(
                    Icons.code,
                    color:
                        AppTheme.secondaryColor,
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