import 'dart:ui';
import 'package:flutter/material.dart';

/// عشان نقدر نوقف/نشغّل الأنيميشن حسب ظهور الصفحة،
final RouteObserver<PageRoute<dynamic>> appRouteObserver = RouteObserver<PageRoute<dynamic>>();

class BloodDynamicGradientTextCard extends StatefulWidget {
  const BloodDynamicGradientTextCard({
    super.key,
    this.maxWidth = 820,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    this.verse = 'وَمَنْ أَحْيَاهَا فَكَأَنَّمَا أَحْيَا النَّاسَ جَمِيعًا',
    this.reference = 'المائدة: ٣٢',
    this.fontSize = 22,
    this.refFontSize = 12,
    this.glassOpacity = .25,
    this.flowDuration = const Duration(milliseconds: 4200), // أبطأ افتراضيًا
  });

  final double maxWidth;
  final EdgeInsetsGeometry padding;
  final String verse;
  final String reference;
  final double fontSize;
  final double refFontSize;
  final double glassOpacity;
  final Duration flowDuration;

  @override
  State<BloodDynamicGradientTextCard> createState() =>
      _BloodDynamicGradientTextCardState();
}

/// يدعم الإيقاف الذكي للأنيميشن:
/// - لما التطبيق يروح background (paused) نوقفه
/// - لما الصفحة تتغطى بصفحة تانية (pushNext) نوقفه
/// - لما نرجع للصفحة (popNext / resumed) نشغّله
class _BloodDynamicGradientTextCardState extends State<BloodDynamicGradientTextCard>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver, RouteAware {

  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ctrl = AnimationController(vsync: this, duration: widget.flowDuration)..repeat();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _ctrl.stop();
    } else if (state == AppLifecycleState.resumed) {
      _ctrl.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final modalRoute = ModalRoute.of(context);
    if (modalRoute is PageRoute) {
      appRouteObserver.subscribe(this, modalRoute);
    }
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    _ctrl.dispose();
    super.dispose();
  }

  // RouteAware
  @override
  void didPushNext() {
    // صفحة تانية فوقنا
    _ctrl.stop();
  }

  @override
  void didPopNext() {
    // رجعنا لصفحتنا
    _ctrl.repeat();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // الجزء الثابت من الكارد لا يعاد بناؤه مع كل frame
    final referenceText = Text(
      '— ${widget.reference} —',
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(
        color: Colors.black.withValues(alpha: .78),
        fontWeight: FontWeight.w700,
        fontSize: widget.refFontSize,
        letterSpacing: .2,
      ),
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: widget.maxWidth),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                // خلفية زجاجية فقط (ثابتة)
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: Container(color: Colors.white.withValues(alpha: widget.glassOpacity)),
                ),
                // إطار ولمعة خفيفة (ثابت)
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFE53935).withValues(alpha: .25),
                      width: 1.0,
                    ),
                    boxShadow: const [
                      // ثابتة لتقليل إعادة الرسم
                      BoxShadow(
                        color: Color(0x14FFC107), // ~ .08 opacity
                        blurRadius: 10,
                        spreadRadius: .3,
                      ),
                    ],
                  ),
                ),

                // المحتوى
                Padding(
                  padding: widget.padding,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // فقط النص هو المتحرك — ملفوف داخل RepaintBoundary
                      RepaintBoundary(
                        child: _AnimatedFlowingVerse(
                          controller: _ctrl,
                          text: widget.verse,
                          fontSize: widget.fontSize,
                        ),
                      ),
                      const SizedBox(height: 6),
                      referenceText,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// يبني النص المتدفّق فقط (لتقليل إعادة بناء بقية الكارد)
class _AnimatedFlowingVerse extends StatelessWidget {
  const _AnimatedFlowingVerse({
    required this.controller,
    required this.text,
    required this.fontSize,
  });

  final AnimationController controller;
  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // AnimatedBuilder هنا يلفّ النص فقط
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value;

        return ShaderMask(
          shaderCallback: (rect) {
            // جريديانت الدم يتحرك ببطء عبر الحروف
            return LinearGradient(
              begin: Alignment(-1.0 + 1.4 * t, 0),
              end: Alignment( 1.0 + 1.4 * t, 0),
              colors: const [
                Color(0xFF6A0000), // خمري غامق
                Color(0xFFB71C1C), // أحمر داكن
                Color(0xFFD32F2F), // أحمر
                Color(0xFFE53935), // أحمر فاتح
                Color(0xFFFF7043), // برتقالي دموي
                Color(0xFFF84959), // ذهبي لمعة
                Color(0xFFD32F2F),
                Color(0xFF6A0000),
              ],
              stops: const [0, .12, .25, .45, .65, .82, .92, 1],
              tileMode: TileMode.mirror,
            ).createShader(rect);
          },
          blendMode: BlendMode.srcIn,
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontFamilyFallback: const ['Amiri','Reem Kufi','Cairo','Rubik'],
              fontSize: fontSize,
              height: 1.35,
              fontWeight: FontWeight.w900,
              letterSpacing: .15,
              color: Colors.white, // لزوم الـ srcIn
              shadows: const [
                Shadow(blurRadius: 8, color: Color(0x50000000), offset: Offset(0,1.5)),
              ],
            ),
          ),
        );
      },
    );
  }
}