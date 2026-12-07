import 'dart:typed_data';

class ProfileConnection {
  const ProfileConnection({required this.platform, required this.url});

  final String platform;
  final String url;
}

class ProfileData {
  const ProfileData({
    required this.username,
    required this.fullName,
    required this.email,
    required this.dateOfBirth,
    required this.bio,
    required this.connections,
    this.profileImageBytes,
  });

  final String username;
  final String fullName;
  final String email;
  final DateTime? dateOfBirth;
  final String bio;
  final List<ProfileConnection> connections;
  final Uint8List? profileImageBytes;

  static final sample = ProfileData(
    username: 'tayanadhif',
    fullName: 'Nadhif Aydin Adinandra',
    email: 'tayanadhif@gmail.com',
    dateOfBirth: DateTime(2007, 3, 17),
    bio:
        'Computer Science student at Universitas Indonesia interested in '
        'programming, mathematics, and game development. Outside of academics, '
        'I also create gaming content on YouTube, sharing gameplay, longplays, '
        'and other gaming projects. Feel free to check out my channel and see '
        'what I do beyond Fasilkom. I also enjoy exploring new technologies and '
        'staying up-to-date with the latest trends in the tech world. My passion '
        'for learning drives me to continuously improve my skills and contribute '
        'to exciting projects.',
    connections: const [
      ProfileConnection(
        platform: 'YouTube',
        url: 'https://www.youtube.com/@tayanadhif',
      ),
      ProfileConnection(
        platform: 'GitHub',
        url: 'https://github.com/tayanadhif/',
      ),
      ProfileConnection(
        platform: 'LinkedIn',
        url: 'https://www.linkedin.com/in/nadhif-aydin-adinan',
      ),
      ProfileConnection(
        platform: 'Instagram',
        url: 'https://www.instagram.com/tayanadhif/',
      ),
      ProfileConnection(
        platform: 'TikTok',
        url: 'https://www.tiktok.com/@tayanadhif',
      ),
      ProfileConnection(
        platform: 'Roblox',
        url: 'https://www.roblox.com/id/users/2246698592/profile',
      ),
    ],
  );
}
