import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';

import 'package:hayah/Model/user_model.dart';
import 'package:hayah/Provider/profile_provider.dart';
import 'package:hayah/Utils/dimensions.dart';
import 'package:hayah/Utils/custom_color.dart';

/// كارني الهوية — كارت بروفايل ثلاثي الأبعاد (3D tilt)
/// تصميم مستوحى من بطاقات الهوية الرسمية
class ProfileHeader extends StatefulWidget {
  final UserData? userData;
  const ProfileHeader({super.key, required this.userData});

  @override
  State<ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends State<ProfileHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tiltController;
  late Animation<Offset> _tiltAnim;
  Offset _tilt = Offset.zero;
  bool _animatingBack = false;

  @override
  void initState() {
    super.initState();
    _tiltController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() {
            _tilt = Offset.zero;
            _animatingBack = false;
          });
        }
      });
    _tiltAnim = const AlwaysStoppedAnimation(Offset.zero);
  }

  @override
  void dispose() {
    _tiltController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails d, Size size) {
    if (_animatingBack) {
      _tiltController.stop();
      _animatingBack = false;
    }
    // ميل أقصى ~8 درجات في كل اتجاه
    final dx = (d.delta.dx / size.width) * 0.4;
    final dy = -(d.delta.dy / size.height) * 0.4;
    setState(() {
      _tilt = Offset(
        (_tilt.dx + dx).clamp(-0.15, 0.15),
        (_tilt.dy + dy).clamp(-0.15, 0.15),
      );
    });
  }

  void _onPanEnd(DragEndDetails d) {
    // رجوع ناعم بالـ spring-like curve للوضع الأصلي
    _tiltAnim = Tween<Offset>(begin: _tilt, end: Offset.zero)
        .animate(CurvedAnimation(
      parent: _tiltController,
      curve: Curves.easeOutBack,
    ));
    setState(() => _animatingBack = true);
    _tiltController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return FadeInDown(
      duration: const Duration(milliseconds: 700),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth = constraints.maxWidth;
          final cardHeight = cardWidth * 0.62;

          return GestureDetector(
            onPanUpdate: (d) => _onPanUpdate(d, Size(cardWidth, cardHeight)),
            onPanEnd: _onPanEnd,
            child: AnimatedBuilder(
              animation: _tiltController,
              builder: (context, _) {
                final tilt = _animatingBack ? _tiltAnim.value : _tilt;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0015) // منظور 3D
                    ..rotateX(tilt.dy)
                    ..rotateY(tilt.dx),
                  child: _IdCard(
                    userData: widget.userData,
                    width: cardWidth,
                    height: cardHeight,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _IdCard extends StatefulWidget {
  final UserData? userData;
  final double width;
  final double height;

  const _IdCard({required this.userData, required this.width, required this.height});

  @override
  State<_IdCard> createState() => _IdCardState();
}

class _IdCardState extends State<_IdCard>
    with SingleTickerProviderStateMixin {
  // لمعة ضوئية بتعدي على الكارت بشكل دوري — إحساس بالـ premium
  late final AnimationController _shineController;

  @override
  void initState() {
    super.initState();
    _shineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();
  }

  @override
  void dispose() {
    _shineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userData = widget.userData;
    final width = widget.width;
    final height = widget.height;
    final memberId = (userData?.id ?? '')
        .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')
        .toUpperCase();
    final memberCode = memberId.length >= 10
        ? memberId.substring(memberId.length - 10)
        : memberId.padLeft(10, '0');
    final memberSince = userData?.createdAt?.year;
    final location = [
      userData?.governorate,
      userData?.center,
    ].where((s) => s != null && s.isNotEmpty).join(' - ');

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF7A0C0C),
            Color(0xFFB71C1C),
            Color(0xFFE53935),
            Color(0xFF8A0303),
          ],
          stops: [0.0, 0.35, 0.75, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7A0C0C).withValues(alpha: 0.5),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // زخارف دائرية شفافة — إحساس بالعمق
          Positioned(
            top: -height * 0.25,
            left: -width * 0.15,
            child: _Circle(size: height * 0.7, opacity: 0.07),
          ),
          Positioned(
            bottom: -height * 0.3,
            right: -width * 0.1,
            child: _Circle(size: height * 0.8, opacity: 0.06),
          ),
          Positioned(
            top: height * 0.35,
            right: width * 0.55,
            child: _Circle(size: height * 0.35, opacity: 0.05),
          ),

          // المحتوى
          Padding(
            padding: EdgeInsets.all(Dimensions.spaceM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // الشعار + شريحة + أيقونة NFC + رقم العضوية
                Row(
                  children: [
                    _LogoMark(),
                    SizedBox(width: Dimensions.spaceS),
                    const _CardChip(),
                    const Spacer(),
                    Icon(
                      Icons.contactless,
                      color: Colors.white.withValues(alpha: 0.5),
                      size: Dimensions.iconM,
                    ),
                    SizedBox(width: Dimensions.spaceXS),
                    if (memberCode.isNotEmpty)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: Dimensions.spaceS,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius:
                              BorderRadius.circular(Dimensions.radiusS),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Text(
                          'ID $memberCode',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: Dimensions.fontTiny,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: Dimensions.spaceS),

                // الجسم: صورة + بيانات
                Expanded(
                  child: Row(
                    children: [
                      _IdPhoto(userData: userData),
                      SizedBox(width: Dimensions.spaceM),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              userData != null
                                  ? '${userData.firstName} ${userData.secondName}'
                                  : 'مستخدم',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: Dimensions.fontExtraLarge,
                                fontWeight: FontWeight.w900,
                                height: 1.15,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: Dimensions.spaceXS),
                            _InfoLine(
                              icon: Icons.bloodtype,
                              text: 'فصيلة الدم: ${userData?.bloodType ?? 'غير محدد'}',
                              highlight: true,
                            ),
                            if (location.isNotEmpty)
                              _InfoLine(
                                icon: Icons.place_outlined,
                                text: location,
                              ),
                            if (memberSince != null)
                              _InfoLine(
                                icon: Icons.card_membership_outlined,
                                text: 'عضو منذ $memberSince',
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // شريط سفلي: رمز شريطي زخرفي
                _BarcodeStrip(width: width),
              ],
            ),
          ),

          // لمعة ضوئية دورية — فوق كل المحتوى
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _shineController,
                builder: (context, _) {
                  final t = _shineController.value;
                  return FractionalTranslation(
                    translation: Offset(-1.4 + t * 2.8, 0),
                    child: Container(
                      width: width * 0.38,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Colors.transparent,
                            Colors.white.withValues(alpha: 0.13),
                            Colors.white.withValues(alpha: 0.28),
                            Colors.white.withValues(alpha: 0.13),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.35, 0.5, 0.65, 1.0],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// شريحة ذهبية بشكل بطاقات الائتمان — تفصيلة "premium"
class _CardChip extends StatelessWidget {
  const _CardChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 24,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE8C97A), Color(0xFFB8912F), Color(0xFFE8C97A)],
        ),
        border: Border.all(color: const Color(0xFF8A6D1F), width: 0.8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            color: const Color(0xFF8A6D1F).withValues(alpha: 0.7),
          ),
          const SizedBox(height: 2),
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            color: const Color(0xFF8A6D1F).withValues(alpha: 0.7),
          ),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  final double size;
  final double opacity;
  const _Circle({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }
}

class _LogoMark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.35),
              width: 1.2,
            ),
          ),
          child: const Icon(
            Icons.bloodtype,
            color: Colors.white,
            size: 18,
          ),
        ),
        SizedBox(width: Dimensions.spaceXS),
        Text(
          'HAYAH+',
          style: TextStyle(
            color: Colors.white,
            fontSize: Dimensions.fontMedium,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}

class _IdPhoto extends StatelessWidget {
  final UserData? userData;
  const _IdPhoto({required this.userData});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileProvider>();
    final photoUrl = userData?.photoUrl;
    final hasPhoto = photoUrl != null && photoUrl.isNotEmpty;

    return GestureDetector(
      onTap: provider.isUploadingAvatar
          ? null
          : () => provider.pickAndUploadAvatar(context),
      child: Stack(
        children: [
          // صورة على شكل مستطيل مدور — زي صور بطاقات الهوية
          Container(
            width: 74,
            height: 96,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                colors: [Colors.white, Color(0xFFFFCDD2)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: hasPhoto
                  ? CachedNetworkImage(
                      imageUrl: photoUrl,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: const Color(0xFFFEE2E2),
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: CustomColors.COLOR_PRIMARY,
                          ),
                        ),
                      ),
                      errorWidget: (_, __, ___) => Image.asset(
                        'assets/images/person.png',
                        fit: BoxFit.cover,
                      ),
                    )
                  : Image.asset(
                      'assets/images/person.png',
                      fit: BoxFit.cover,
                    ),
            ),
          ),
          // بادج الكاميرا
          Positioned(
            bottom: -2,
            left: -2,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Icon(
                provider.isUploadingAvatar
                    ? Icons.hourglass_top
                    : Icons.photo_camera,
                size: 13,
                color: CustomColors.COLOR_PRIMARY,
              ),
            ),
          ),
          if (provider.isUploadingAvatar)
            Positioned.fill(
              child: Container(
                width: 74,
                height: 96,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.black38,
                ),
                child: const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool highlight;

  const _InfoLine({
    required this.icon,
    required this.text,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 3),
      child: Row(
        children: [
          Icon(
            icon,
            size: Dimensions.iconXS,
            color: highlight
                ? const Color(0xFFFFCDD2)
                : Colors.white.withValues(alpha: 0.8),
          ),
          SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                color: highlight
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.85),
                fontSize: Dimensions.fontSmall,
                fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _BarcodeStrip extends StatelessWidget {
  final double width;
  const _BarcodeStrip({required this.width});

  @override
  Widget build(BuildContext context) {
    // باركود زخرفي — عرضه يتبع الكارت
    const bars = [3, 1, 2, 1, 4, 2, 1, 3, 1, 2, 4, 1, 2, 3, 1];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < bars.length; i++)
          Container(
            width: bars[i] * 1.6,
            height: 22,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            color: Colors.white.withValues(alpha: 0.75),
          ),
      ],
    );
  }
}
