import 'package:material_ui/material_ui.dart';

import 'weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  City city = City.erdenet;
  Weather? weather;
  String? error;
  int requestNumber = 0;

  @override
  void initState() {
    super.initState();
    load(city);
  }

  Future<void> load(City selection) async {
    final number = ++requestNumber;
    setState(() {
      city = selection;
      weather = null;
      error = null;
    });
    try {
      final result = await fetchWeather(selection);
      // Хот солигдсон бол өмнөх хүсэлтийн хариуг алгасна.
      if (mounted && number == requestNumber) {
        setState(() => weather = result);
      }
    } catch (e) {
      if (mounted && number == requestNumber) {
        setState(
          () => error = e is WeatherError
              ? e.message
              : 'Цаг агаарын мэдээллийг уншиж чадсангүй.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = weather;
    final message = error;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final code = result?.icon ?? '';
    final colors = switch (code) {
      '01d' => const [Color(0xffffe197), Color(0xffffb755)],
      _ when code.endsWith('n') => const [Color(0xff444480), Color(0xff202949)],
      '09d' || '10d' || '11d' => const [Color(0xff326ba2), Color(0xff224e76)],
      '13d' => const [Color(0xffd0f1ff), Color(0xff95d1e2)],
      _ => const [Color(0xffdceafa), Color(0xffb2cce4)],
    };
    final ink = colors.first.computeLuminance() < .4
        ? Colors.white
        : const Color(0xff173751);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xfff3f7fb),
        foregroundColor: const Color(0xff173751),
        title: const Text(
          'Лаб 7 — Weather App',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          PopupMenuButton<City>(
            tooltip: 'Байршил сонгох',
            initialValue: city,
            icon: const Icon(Icons.location_on_outlined),
            onSelected: load,
            itemBuilder: (_) => [
              for (final item in City.values)
                CheckedPopupMenuItem(
                  value: item,
                  checked: item == city,
                  child: Text(item.nameMn),
                ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xfff3f7fb), Color(0xffdee9f3)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Container(
              width: 370,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(34),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x2856738e),
                    blurRadius: 30,
                    offset: Offset(0, 14),
                  ),
                ],
              ),
              child: CustomPaint(
                painter: const _Hills(),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 32, 28, 35),
                  child: DefaultTextStyle(
                    style: TextStyle(color: ink, fontSize: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          city.nameMn,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TweenAnimationBuilder<double>(
                          key: ValueKey((city, result, message)),
                          tween: Tween(begin: 0, end: 1),
                          duration: reducedMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 450),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) => Opacity(
                            opacity: value,
                            child: Transform.translate(
                              offset: Offset(0, (1 - value) * 12),
                              child: child,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (result != null) ...[
                                Text(result.updatedAt),
                                const SizedBox(height: 16),
                                Text(
                                  '${result.temperature.round()}°C',
                                  style: const TextStyle(
                                    fontSize: 72,
                                    fontWeight: FontWeight.w300,
                                    letterSpacing: -3,
                                  ),
                                ),
                                _SkyIcon(code),
                                Text(
                                  result.description,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 23,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: ink.withValues(alpha: .08),
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 9,
                                    ),
                                    child: Wrap(
                                      alignment: WrapAlignment.center,
                                      spacing: 8,
                                      children: [
                                        Icon(
                                          Icons.air_rounded,
                                          color: ink,
                                          size: 20,
                                        ),
                                        Text(
                                          'Салхи: ${result.windKmh.toStringAsFixed(1)} км/ц',
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ] else if (message != null) ...[
                                const _SkyIcon('offline'),
                                SelectableText(
                                  message,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 22),
                                FilledButton.icon(
                                  onPressed: () => load(city),
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text('Дахин оролдох'),
                                ),
                              ] else ...[
                                const SizedBox(height: 56),
                                const CircularProgressIndicator(),
                                const SizedBox(height: 20),
                                const Text('Цаг агаар ачаалж байна…'),
                                const SizedBox(height: 40),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Дүрсийг icon кодоор давхарлан зурдаг тул нэмэлт зураг татахгүй.
class _SkyIcon extends StatelessWidget {
  const _SkyIcon(this.code);
  final String code;

  @override
  Widget build(BuildContext context) {
    final family = code.startsWith('offline') ? '' : code.substring(0, 2);
    final night = code.endsWith('n');
    final clear = family == '01';
    final accent = switch (family) {
      '09' || '10' => Icons.water_drop_rounded,
      '11' => Icons.bolt_rounded,
      '13' => Icons.ac_unit_rounded,
      '50' => Icons.waves_rounded,
      _ => null,
    };
    const shadow = [
      Shadow(color: Color(0x40507491), blurRadius: 9, offset: Offset(0, 4)),
    ];
    return ExcludeSemantics(
      child: SizedBox(
        width: 154,
        height: 142,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 126,
              height: 126,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x80ffffff), Color(0x00ffffff)],
                ),
              ),
            ),
            if (clear || family == '02')
              Align(
                alignment: clear
                    ? Alignment.center
                    : const Alignment(.55, -.45),
                child: Icon(
                  night ? Icons.nightlight_round : Icons.wb_sunny_rounded,
                  size: clear ? 90 : 62,
                  color: night
                      ? const Color(0xffffe6ae)
                      : const Color(0xffffb323),
                  shadows: shadow,
                ),
              ),
            if (family == '03' || family == '04')
              const Align(
                alignment: Alignment(.6, -.45),
                child: Icon(
                  Icons.cloud_rounded,
                  size: 74,
                  color: Color(0xff95b6d3),
                ),
              ),
            if (!clear)
              Icon(
                code == 'offline'
                    ? Icons.cloud_off_rounded
                    : Icons.cloud_rounded,
                size: 100,
                color: Colors.white,
                shadows: shadow,
              ),
            if (accent != null)
              Align(
                alignment: const Alignment(.28, .65),
                child: Icon(
                  accent,
                  size: 36,
                  color: family == '11'
                      ? const Color(0xffffc339)
                      : const Color(0xff76ceff),
                  shadows: shadow,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Hills extends CustomPainter {
  const _Hills();

  @override
  void paint(Canvas canvas, Size size) {
    // Доод хоёр толгодыг картын хэмжээтэй харьцуулан зурна.
    for (final layer in [0, 1]) {
      final w = size.width;
      final h = size.height;
      final y = h - 28 + layer * 15;
      final path = Path()
        ..moveTo(0, y)
        ..cubicTo(
          w * .3,
          y - 58 + layer * 57,
          w * .64,
          y + 48 - layer * 88,
          w,
          y - 28,
        )
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..color = layer == 0
              ? const Color(0x167497ac)
              : const Color(0x20507191),
      );
    }
  }

  @override
  bool shouldRepaint(_Hills oldDelegate) => false;
}
