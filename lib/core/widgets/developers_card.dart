import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_colors.dart';

/// One entry in the "Developers" card on the About screens.
class DeveloperInfo {
  final String name;
  final String role;
  final String? phone;
  final String? email;

  /// Asset path of the developer's photo; falls back to a person icon.
  final String? photo;

  const DeveloperInfo({
    required this.name,
    required this.role,
    this.phone,
    this.email,
    this.photo,
  });
}

/// Team shown on every About screen (CWTS / ROTC, student / officer).
const List<DeveloperInfo> kDevelopers = [
  DeveloperInfo(
    name: 'Piolo M. Privado',
    role: 'Full Stack Developer',
    phone: '+63 912 345 6789',
    email: 'piolo.privado@marsu.edu.ph',
    photo: 'assets/images/developers/privado.jpg',
  ),
  DeveloperInfo(
    name: 'Jojo J. Malangis',
    role: 'Frontend Developer',
    phone: '+63 917 987 6543',
    email: 'jojo.malangis@marsu.edu.ph',
    photo: 'assets/images/developers/malangis.jpg',
  ),
  DeveloperInfo(
    name: 'John Lorenz J. Mira',
    role: 'Lead Backend Developer',
    phone: '+63 905 123 4567',
    email: 'johnlorenz.mira@marsu.edu.ph',
    photo: 'assets/images/developers/mira.jpg',
  ),
  DeveloperInfo(
    name: 'Niño Emmanuel R. Noche',
    role: 'Tester / Documentation',
    phone: '+63 906 765 4321',
    email: 'nino.noche@marsu.edu.ph',
    photo: 'assets/images/developers/noche.jpg',
  ),
];

/// Maroon "Developers" tab sitting on top of a white card that lists each
/// developer with an avatar, name, role and tappable phone / email chips.
class DevelopersCard extends StatelessWidget {
  final List<DeveloperInfo> developers;

  const DevelopersCard({super.key, this.developers = kDevelopers});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header tab
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: const BoxDecoration(
            color: AppColors.primaryMaroon,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.groups, color: AppColors.white, size: 20),
              SizedBox(width: 8),
              Text(
                'Developers',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        // Card body
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(AppColors.radius),
              bottomLeft: Radius.circular(AppColors.radius),
              bottomRight: Radius.circular(AppColors.radius),
            ),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              for (var i = 0; i < developers.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    color: AppColors.border,
                    indent: 14,
                    endIndent: 14,
                  ),
                _DeveloperRow(info: developers[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DeveloperRow extends StatelessWidget {
  final DeveloperInfo info;

  const _DeveloperRow({required this.info});

  @override
  Widget build(BuildContext context) {
    final hasContacts = info.phone != null || info.email != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          _DeveloperAvatar(photo: info.photo),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.name,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryMaroon,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  info.role,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontStyle: FontStyle.italic,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (hasContacts) ...[
            const SizedBox(width: 8),
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (info.phone != null)
                    _ContactChip(
                      icon: Icons.phone,
                      label: info.phone!,
                      uri: Uri(
                        scheme: 'tel',
                        path: info.phone!.replaceAll(' ', ''),
                      ),
                    ),
                  if (info.phone != null && info.email != null)
                    const SizedBox(height: 8),
                  if (info.email != null)
                    _ContactChip(
                      icon: Icons.email,
                      label: info.email!,
                      uri: Uri(scheme: 'mailto', path: info.email!),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DeveloperAvatar extends StatelessWidget {
  final String? photo;

  const _DeveloperAvatar({this.photo});

  static const _fallback = Icon(
    Icons.person,
    color: AppColors.primaryMaroon,
    size: 32,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.goldLight,
        border: Border.all(color: AppColors.primaryMaroon, width: 2),
      ),
      child: ClipOval(
        child: photo == null
            ? _fallback
            : Image.asset(
                photo!,
                fit: BoxFit.cover,
                width: 52,
                height: 52,
                errorBuilder: (_, _, _) => _fallback,
              ),
      ),
    );
  }
}

class _ContactChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Uri uri;

  const _ContactChip({
    required this.icon,
    required this.label,
    required this.uri,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      elevation: 1.5,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => launchUrl(uri),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primaryMaroon, size: 14),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
