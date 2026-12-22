import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../theme/design_tokens.dart';
import '../../../../widgets/core/index.dart';
import '../../../../services/api_service.dart';

/// Home Screen - replicates the original HTML index.html structure
/// Sections: Hero, Upcoming Tournaments, Games Gallery, News, Footer
class HomeScreen extends StatefulWidget {
  final ScrollController? scrollController;

  const HomeScreen({
    super.key,
    this.scrollController,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ScrollController _scrollController;
  bool _isScrolled = false;
  late final ApiService _apiService;
  List<Tournament> _upcomingTournaments = [];
  List<Game> _supportedGames = [];
  List<NewsItem> _news = [];

  @override
  void initState() {
    super.initState();
    _scrollController = widget.scrollController ?? ScrollController();
    _apiService = ApiService();
    _loadData();
  }

  Future<void> _loadData() async {
    final tournaments = await _apiService.listTournaments();
    final games = await _apiService.listGames();
    final news = await _apiService.listTournaments(); // reuse tournament list as news placeholder
    setState(() {
      _upcomingTournaments = tournaments;
      _supportedGames = games;
      _news = List.from(news.take(3));
    });
  }

  @override
  void dispose() {
    if (widget.scrollController == null) {
      _scrollController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomCursor(
        child: Stack(
          children: [
            // Main content
            NotificationListener<ScrollNotification>(
              onNotification: (notification) => false,
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  children: [
                    // Hero Section
                    _buildHeroSection(),

                    // Upcoming Tournaments Section
                    _buildUpcomingTournamentsSection(),

                    // Games Gallery Section
                    _buildGamesGallerySection(),

                    // News Section
                    _buildNewsSection(),

                    // Footer
                    _buildFooter(),
                  ],
                ),
              ),
            ),

            // Navbar (fixed at top)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ResponsiveNavbar(
                items: [
                  NavItem(label: 'Home', onTap: () {}),
                  NavItem(label: 'Tournaments', onTap: () {}),
                  NavItem(label: 'Games', onTap: () {}),
                  NavItem(label: 'News', onTap: () {}),
                  NavItem(label: 'Community', onTap: () {}),
                ],
                logo: ShaderMask(
                  shaderCallback: (bounds) => GalacticButton._gradients[0].createShader(bounds),
                  child: Text(
                    'GALACTIC',
                    style: GalacticTypography.logoText,
                  ),
                ),
                actions: [
                  GalacticButton(
                    text: 'Register',
                    onPressed: () {},
                    gradientIndex: 1,
                    isSmall: true,
                  ),
                ],
                isScrolled: _isScrolled,
              ),
            ),

            // Back to Top Button
            BackToTopButton(
              scrollController: _scrollController,
              gradientIndex: 1,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            GalacticColors.bgDarkPurple,
            GalacticColors.bgPurple,
          ],
        ),
      ),
      child: Stack(
        children: [
          // Background decorative elements
          Positioned.fill(
            child: Opacity(
              opacity: 0.1,
              child: Image.network(
                'https://images.unsplash.com/photo-1493711662062-fa541adb3fc8?w=1920',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: GalacticGradients.gradientMesh1,
                    ),
                  );
                },
              ),
            ),
          ),

          // Gradient mesh overlay
          Positioned.fill(
            child: CustomPaint(
              painter: _HeroMeshPainter(),
            ),
          ),

          // Hero content
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: GalacticSpacing.xxxl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Subtitle
                  ShaderMask(
                    shaderCallback: (bounds) =>
                        GalacticButton._gradients[2].createShader(bounds),
                    child: Text(
                      'UNIVERSAL GAMING TOURNAMENTS',
                      style: GalacticTypography.heroSubtitle,
                      textAlign: TextAlign.center,
                    ),
                  )
                      .animate()
                      .fadeIn(
                        duration: GalacticTransitions.transitionNormal,
                        curve: GalacticTransitions.cubicOut,
                      )
                      .slideY(begin: 0.5, end: 0),

                  const SizedBox(height: GalacticSpacing.md),

                  // Main title
                  ShaderMask(
                    shaderCallback: (bounds) =>
                        GalacticButton._gradients[0].createShader(bounds),
                    child: Text(
                      'GALACTIC\nTOURNAMENT',
                      style: GalacticTypography.heroTitle,
                      textAlign: TextAlign.center,
                    ),
                  )
                      .animate()
                      .fadeIn(
                        duration: GalacticTransitions.transitionSlow,
                        curve: GalacticTransitions.cubicOut,
                        delay: 200.ms,
                      )
                      .slideY(begin: 0.5, end: 0, delay: 200.ms),

                  const SizedBox(height: GalacticSpacing.lg),

                  // Description
                  Text(
                    'Compete across PC, mobile, and console in the ultimate\ncross-platform esports championship',
                    style: GalacticTypography.heroDescription,
                    textAlign: TextAlign.center,
                  )
                      .animate()
                      .fadeIn(
                        duration: GalacticTransitions.transitionNormal,
                        curve: GalacticTransitions.cubicOut,
                        delay: 400.ms,
                      )
                      .slideY(begin: 0.3, end: 0, delay: 400.ms),

                  const SizedBox(height: GalacticSpacing.xxxl),

                  // CTA Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GalacticButton(
                        text: 'Join Tournament',
                        onPressed: () {},
                        gradientIndex: 1,
                        icon: Icons.sports_esports,
                      )
                          .animate()
                          .fadeIn(
                            duration: GalacticTransitions.transitionNormal,
                            curve: GalacticTransitions.cubicOut,
                            delay: 600.ms,
                          )
                          .slideY(begin: 0.3, end: 0, delay: 600.ms),

                      const SizedBox(width: GalacticSpacing.lg),

                      GalacticButton(
                        text: 'Watch Live',
                        onPressed: () {},
                        gradientIndex: 2,
                        isOutlined: true,
                        icon: Icons.live_tv,
                      )
                          .animate()
                          .fadeIn(
                            duration: GalacticTransitions.transitionNormal,
                            curve: GalacticTransitions.cubicOut,
                            delay: 700.ms,
                          )
                          .slideY(begin: 0.3, end: 0, delay: 700.ms),
                    ],
                  ),

                  const SizedBox(height: GalacticSpacing.xxxl),

                  // Stats row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildStatItem('50+', 'GAMES'),
                      const SizedBox(width: GalacticSpacing.xxxl),
                      _buildStatItem('10K+', 'PLAYERS'),
                      const SizedBox(width: GalacticSpacing.xxxl),
                      _buildStatItem('\$1M+', 'PRIZE POOL'),
                      const SizedBox(width: GalacticSpacing.xxxl),
                      _buildStatItem('12', 'PLATFORMS'),
                    ],
                  )
                      .animate()
                      .fadeIn(
                        duration: GalacticTransitions.transitionNormal,
                        curve: GalacticTransitions.cubicOut,
                        delay: 800.ms,
                      )
                      .slideY(begin: 0.3, end: 0, delay: 800.ms),
                ],
              ),
            ),
          ),

          // Scroll indicator
          Positioned(
            bottom: GalacticSpacing.xxxl,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Text(
                  'SCROLL DOWN',
                  style: GalacticTypography.caption.copyWith(
                    color: GalacticColors.textWhiteAlpha50,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: GalacticSpacing.sm),
                Container(
                  width: 2,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: GalacticButton._gradients[0],
                  ),
                )
                    .animate(
                      onComplete: (controller) => controller.repeat(reverse: true),
                    )
                    .scaleY(
                      duration: 1000.ms,
                      curve: Curves.easeInOut,
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) =>
              GalacticButton._gradients[0].createShader(bounds),
          child: Text(
            value,
            style: GalacticTypography.statValue,
          ),
        ),
        const SizedBox(height: GalacticSpacing.xs),
        Text(
          label,
          style: GalacticTypography.statLabel,
        ),
      ],
    );
  }

  Widget _buildUpcomingTournamentsSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: GalacticSpacing.sectionSpacing,
        horizontal: GalacticSpacing.xxxl,
      ),
      color: GalacticColors.bgDarkPurple,
      child: Column(
        children: [
          // Section Header
          SectionHeader(
            subtitle: 'Upcoming Events',
            title: 'Next Tournaments',
            subtitleGradientIndex: 1,
            titleGradientIndex: 1,
          ),

          const SizedBox(height: GalacticSpacing.xxxl),

          // Tournament Cards
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 768;

              return Column(
                children: _upcomingTournaments.map((tournament) => _buildTournamentCard(tournament)).toList(),
              );
            },
          ),

          const SizedBox(height: GalacticSpacing.xxxl),

          // View All Button
          GalacticButton(
            text: 'View All Tournaments',
            onPressed: () {},
            gradientIndex: 1,
            isOutlined: true,
            icon: Icons.arrow_forward,
          ),
        ],
      ),
    );
  }

  Widget _buildTournamentCard(Tournament tournament) {
    return TournamentCard(
      title: tournament.name,
      subtitle: tournament.game,
      date: tournament.createdAt.toString().split(' ').first,
      prize: '\${50000}', // placeholder
      gameIcon: _getGameIcon(tournament.game),
      tag: _getTag(tournament.type),
      tagGradientIndex: _getTagGradientIndex(tournament.type),
      onTap: () {},
      isLeft: true,
    );
  }

  String _getGameIcon(String? game) {
    final icons = {'VALORANT': '🎮', 'League of Legends': '⚔️', 'Counter-Strike': '💣', 'Dota 2': '🏰', 'Overwatch 2': '🦸'};
    return icons[game] ?? '🎮';
  }

  String _getTag(String? type) {
    final tags = {'open': 'OPEN', 'invitational': 'INV'};
    return tags[type] ?? 'OPEN';
  }

  int _getTagGradientIndex(String? type) {
    final indices = {'open': 1, 'invitational': 2};
    return indices[type] ?? 1;
  }

  Widget _buildGamesGallerySection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: GalacticSpacing.sectionSpacing,
        horizontal: GalacticSpacing.xxxl,
      ),
      color: GalacticColors.bgPurple,
      child: Column(
        children: [
          // Section Header
          SectionHeader(
            subtitle: 'Supported Games',
            title: 'Choose Your Battle',
            subtitleGradientIndex: 2,
            titleGradientIndex: 2,
          ),

          const SizedBox(height: GalacticSpacing.xxxl),

          // Games Grid
          ResponsiveGamesGrid(
            games: _supportedGames,
            spacing: GalacticSpacing.lg,
            runSpacing: GalacticSpacing.lg,
          ),
        ],
      ),
    );
  }

  Widget _buildNewsSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: GalacticSpacing.sectionSpacing,
        horizontal: GalacticSpacing.xxxl,
      ),
      color: GalacticColors.bgDarkPurple,
      child: Column(
        children: [
          // Section Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) =>
                        GalacticButton._gradients[3].createShader(bounds),
                    child: Text(
                      'LATEST NEWS',
                      style: GalacticTypography.sectionSubtitle.copyWith(letterSpacing: 5),
                    ),
                  ),
                  const SizedBox(height: GalacticSpacing.sm),
                  ShaderMask(
                    shaderCallback: (bounds) =>
                        GalacticButton._gradients[3].createShader(bounds),
                    child: Text(
                      'Updates & Announcements',
                      style: GalacticTypography.sectionTitle.copyWith(letterSpacing: 2),
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  foregroundColor: GalacticColors.textWhiteAlpha50,
                  padding: EdgeInsets.zero,
                ),
                child: Text(
                  'View All',
                  style: GalacticTypography.bodySmall.copyWith(
                    decoration: TextDecoration.underline,
                    decorationColor: GalacticColors.textWhiteAlpha50,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: GalacticSpacing.xxxl),

          // News Grid
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth < 768 ? 1 : 3;

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  childAspectRatio: 0.85,
                  crossAxisSpacing: GalacticSpacing.lg,
                  mainAxisSpacing: GalacticSpacing.lg,
                ),
                itemCount: _news.length,
                itemBuilder: (context, index) {
                  final item = _news[index];
                  return NewsCard(
                    imageUrl: item.imageUrl,
                    category: item.category,
                    title: item.title,
                    excerpt: item.excerpt,
                    date: item.date,
                    categoryGradientIndex: item.categoryGradientIndex,
                    onTap: item.onTap,
                  )
                      .animate()
                      .fadeIn(
                        duration: GalacticTransitions.transitionNormal,
                        curve: GalacticTransitions.cubicOut,
                        delay: (100 * index).ms,
                      )
                      .slideY(begin: 0.3, end: 0, delay: (100 * index).ms);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: GalacticSpacing.sectionSpacing,
        horizontal: GalacticSpacing.xxxl,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            GalacticColors.bgPurple,
            GalacticColors.bgDarkPurple,
          ],
        ),
      ),
      child: Column(
        children: [
          // Footer Top - Brand & Links
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Brand
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) =>
                          GalacticButton._gradients[0].createShader(bounds),
                      child: Text(
                        'GALACTIC',
                        style: GalacticTypography.logoText.copyWith(fontSize: 32),
                      ),
                    ),
                    const SizedBox(height: GalacticSpacing.md),
                    Text(
                      'The universal platform for competitive gaming across all devices. Join tournaments, build teams, and compete for glory.',
                      style: GalacticTypography.bodyMedium,
                    ),
                    const SizedBox(height: GalacticSpacing.lg),
                    SocialLinksRow(
                      links: [
                        SocialLinkData(
                          icon: Icons.steam,
                          gradientIndex: 1,
                          onTap: () => _apiService.initiateSocialAuth('steam'),
                        ),
                        SocialLinkData(
                          icon: Icons.game_alert,
                          gradientIndex: 2,
                          onTap: () => _apiService.initiateSocialAuth('google'),
                        ),
                        SocialLinkData(
                          icon: Icons.xbox,
                          gradientIndex: 3,
                          onTap: () => _apiService.initiateSocialAuth('xbox-live'),
                        ),
                        SocialLinkData(
                          icon: Icons.games,
                          gradientIndex: 4,
                          onTap: () => _apiService.initiateSocialAuth('epic'),
                        ),
                      ],
                      spacing: GalacticSpacing.sm,
                    ),
                  ],
                ),
              ),

              // Quick Links
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'QUICK LINKS',
                      style: GalacticTypography.footerHeading,
                    ),
                    const SizedBox(height: GalacticSpacing.md),
                    _buildFooterLink('Home', () {}),
                    _buildFooterLink('Tournaments', () {}),
                    _buildFooterLink('Games', () {}),
                    _buildFooterLink('News', () {}),
                    _buildFooterLink('Community', () {}),
                  ],
                ),
              ),

              // Support
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SUPPORT',
                      style: GalacticTypography.footerHeading,
                    ),
                    const SizedBox(height: GalacticSpacing.md),
                    _buildFooterLink('Help Center', () {}),
                    _buildFooterLink('Contact Us', () {}),
                    _buildFooterLink('FAQ', () {}),
                    _buildFooterLink('Terms of Service', () {}),
                    _buildFooterLink('Privacy Policy', () {}),
                  ],
                ),
              ),

              // Newsletter
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NEWSLETTER',
                      style: GalacticTypography.footerHeading,
                    ),
                    const SizedBox(height: GalacticSpacing.md),
                    Text(
                      'Subscribe for tournament updates and exclusive content.',
                      style: GalacticTypography.bodySmall,
                    ),
                    const SizedBox(height: GalacticSpacing.md),
                    _buildNewsletterForm(),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: GalacticSpacing.xxxl),

          // Footer Bottom
          Container(
            width: double.infinity,
            height: 1,
            decoration: BoxDecoration(
              gradient: GalacticButton._gradients[0],
            ),
          ),

          const SizedBox(height: GalacticSpacing.lg),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '© 2024 Galactic Tournament. All rights reserved.',
                style: GalacticTypography.caption.copyWith(
                  color: GalacticColors.textWhiteAlpha50,
                ),
              ),
              Row(
                children: [
                  _buildFooterLink('Privacy', () {}, isSmall: true),
                  const SizedBox(width: GalacticSpacing.md),
                  _buildFooterLink('Terms', () {}, isSmall: true),
                  const SizedBox(width: GalacticSpacing.md),
                  _buildFooterLink('Cookies', () {}, isSmall: true),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooterLink(String label, VoidCallback onTap, {bool isSmall = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: GalacticSpacing.sm),
      child: GestureDetector(
        onTap: onTap,
        child: Text(
          label,
          style: (isSmall ? GalacticTypography.caption : GalacticTypography.bodyMedium).copyWith(
            color: GalacticColors.textWhiteAlpha50,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }

  Widget _buildNewsletterForm() {
    return Column(
      children: [
        TextField(
          style: GalacticTypography.bodyMedium.copyWith(color: GalacticColors.pureWhite),
          decoration: InputDecoration(
            hintText: 'Enter your email',
            hintStyle: GalacticTypography.bodyMedium.copyWith(
              color: GalacticColors.textWhiteAlpha50,
            ),
            filled: true,
            fillColor: GalacticColors.bgDarkPurple,
            border: OutlineInputBorder(
              borderRadius: GalacticRadii.radius8,
              borderSide: BorderSide(
                color: GalacticColors.borderPurpleAlpha50,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: GalacticRadii.radius8,
              borderSide: BorderSide(
                color: GalacticColors.borderPurpleAlpha50,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: GalacticRadii.radius8,
              borderSide: BorderSide(
                color: GalacticColors.gradientPurple1,
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: GalacticSpacing.md,
              vertical: GalacticSpacing.sm,
            ),
          ),
        ),
        const SizedBox(height: GalacticSpacing.sm),
        GalacticButton(
          text: 'Subscribe',
          onPressed: () {},
          gradientIndex: 1,
          isFullWidth: true,
        ),
      ],
    );
  }
}

/// Hero Mesh Painter - creates the animated gradient mesh background
class _HeroMeshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Mesh 1 - Top left
    paint.shader = RadialGradient(
      center: Alignment(-0.5, -0.5),
      radius: 0.8,
      colors: [
        GalacticColors.gradientPurple1.withOpacity(0.3),
        Colors.transparent,
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    // Mesh 2 - Center
    paint.shader = RadialGradient(
      center: Alignment(0, 0),
      radius: 0.6,
      colors: [
        GalacticColors.gradientBlue1.withOpacity(0.2),
        Colors.transparent,
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    // Mesh 3 - Bottom right
    paint.shader = RadialGradient(
      center: Alignment(0.5, 0.5),
      radius: 0.7,
      colors: [
        GalacticColors.gradientPink1.withOpacity(0.25),
        Colors.transparent,
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// News Item Data
class NewsItem {
  final String imageUrl;
  final String category;
  final String title;
  final String excerpt;
  final String date;
  final int categoryGradientIndex;
  final VoidCallback? onTap;

  const NewsItem({
    required this.imageUrl,
    required this.category,
    required this.title,
    required this.excerpt,
    required this.date,
    this.categoryGradientIndex = 1,
    this.onTap,
  });
}