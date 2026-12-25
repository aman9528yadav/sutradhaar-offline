import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'models/astrology_models.dart';
import 'state/astrology_controller.dart';

class AstrologyScreen extends StatefulWidget {
  final bool darkMode;

  const AstrologyScreen({
    super.key,
    this.darkMode = true,
  });

  @override
  State<AstrologyScreen> createState() => _AstrologyScreenState();
}

class _AstrologyScreenState extends State<AstrologyScreen>
    with SingleTickerProviderStateMixin {
  late final AstrologyController _controller;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _controller = AstrologyController();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.darkMode;
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const accentColor = Color(0xFFF59E0B);

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final activeRashi = _controller.activeRashiDetail;
        final isHindi = _controller.isHindi;

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: cardBg,
            elevation: 0,
            leading: IconButton(
              icon: Icon(LucideIcons.arrowLeft, color: textColor, size: 20),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Row(
              children: [
                const Icon(LucideIcons.sparkles, color: accentColor, size: 20),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Rashifal & Astro',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            actions: [
              // Language Switcher Button
              TextButton.icon(
                onPressed: _controller.toggleLanguage,
                icon: const Icon(LucideIcons.languages, size: 16, color: accentColor),
                label: Text(
                  isHindi ? 'हिंदी' : 'EN',
                  style: const TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: accentColor.withValues(alpha: 0.15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
              ),
              const SizedBox(width: 8),
            ],
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: accentColor,
              labelColor: accentColor,
              unselectedLabelColor: subColor,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: const [
                Tab(icon: Icon(LucideIcons.sun, size: 16), text: 'Rashifal'),
                Tab(icon: Icon(LucideIcons.clock, size: 16), text: 'Choghadiya'),
                Tab(icon: Icon(LucideIcons.heartHandshake, size: 16), text: 'Kundali Match'),
                Tab(icon: Icon(LucideIcons.calendar, size: 16), text: 'Panchang'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Daily Rashifal Grid & Forecast
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isHindi ? 'अपनी राशि चुनें:' : 'Select Your Zodiac Sign (Rashi):',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor),
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 1.1,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: RashiType.values.length,
                      itemBuilder: (ctx, idx) {
                        final r = RashiType.values[idx];
                        final isSelected = _controller.selectedRashi == r;

                        return InkWell(
                          onTap: () => _controller.setSelectedRashi(r),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected ? accentColor.withValues(alpha: 0.2) : cardBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? accentColor : subColor.withValues(alpha: 0.2),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  r.symbol,
                                  style: const TextStyle(fontSize: 22),
                                ),
                                const SizedBox(height: 4),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      isHindi ? r.nameHindi : r.nameEnglish.split(' / ').first,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected ? accentColor : textColor,
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      isHindi ? r.nameEnglish.split(' / ').first : r.nameHindi,
                                      style: TextStyle(fontSize: 10, color: subColor),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Active Rashi Forecast Card
                    Card(
                      color: cardBg,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: accentColor.withValues(alpha: 0.3)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  activeRashi.type.symbol,
                                  style: const TextStyle(fontSize: 28),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isHindi
                                            ? '${activeRashi.type.nameHindi} (${activeRashi.type.nameEnglish})'
                                            : '${activeRashi.type.nameEnglish} (${activeRashi.type.nameHindi})',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: textColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      Text(
                                        'Ruling Planet: ${activeRashi.type.rulingPlanet}',
                                        style: TextStyle(color: subColor, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            Text(
                              isHindi ? 'आज का राशिफल (Daily Forecast):' : 'Daily Horoscope Forecast:',
                              style: const TextStyle(
                                color: accentColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isHindi ? activeRashi.dailyForecastHindi : activeRashi.dailyForecastEnglish,
                              style: TextStyle(color: textColor, fontSize: 14, height: 1.4),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                Chip(
                                  label: Text('Lucky Number: ${activeRashi.luckyNumber}'),
                                  backgroundColor: accentColor.withValues(alpha: 0.15),
                                  labelStyle: const TextStyle(color: accentColor, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                                Chip(
                                  label: Text('Lucky Color: ${activeRashi.luckyColor}'),
                                  backgroundColor: accentColor.withValues(alpha: 0.15),
                                  labelStyle: const TextStyle(color: accentColor, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(LucideIcons.sparkles, color: accentColor, size: 18),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      isHindi ? activeRashi.deityAdviceHindi : activeRashi.deityAdviceEnglish,
                                      style: TextStyle(color: subColor, fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Tab 2: Choghadiya & Muhurat Timeline
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: accentColor.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(LucideIcons.sunMedium, color: accentColor, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isHindi ? 'आज का चौघड़िया (Day Choghadiya Slots)' : 'Today\'s Choghadiya Time Slots',
                                style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                isHindi ? 'सूर्योदय समय के आधार पर गणना की गई' : 'Calculated based on local Sunrise timings',
                                style: TextStyle(color: subColor, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ..._controller.choghadiyaSlots.map((slot) {
                    final isGood = slot.isAuspicious;
                    return Card(
                      color: cardBg,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isGood
                              ? const Color(0xFF10B981).withValues(alpha: 0.4)
                              : Colors.redAccent.withValues(alpha: 0.3),
                        ),
                      ),
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: (isGood ? const Color(0xFF10B981) : Colors.redAccent)
                              .withValues(alpha: 0.15),
                          child: Icon(
                            isGood ? LucideIcons.check : LucideIcons.x,
                            color: isGood ? const Color(0xFF10B981) : Colors.redAccent,
                            size: 18,
                          ),
                        ),
                        title: Text(
                          isHindi ? slot.nameHindi : slot.nameEnglish,
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          'Timing: ${slot.startTimeStr} - ${slot.endTimeStr}',
                          style: TextStyle(color: subColor, fontSize: 12),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: (isGood ? const Color(0xFF10B981) : Colors.redAccent)
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isGood ? 'Shubh' : 'Ashubh',
                            style: TextStyle(
                              color: isGood ? const Color(0xFF10B981) : Colors.redAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),

              // Tab 3: Ashta Koota Kundali Matcher
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      color: cardBg,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: subColor.withValues(alpha: 0.2)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(LucideIcons.heartHandshake, color: accentColor, size: 22),
                              const SizedBox(width: 8),
                              Text(
                                isHindi ? 'अष्टकूट कुंडली मिलान (36 गुण)' : 'Ashta Koota Kundali Matcher (36 Points)',
                                style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          DropdownButtonFormField<RashiType>(
                            value: _controller.boyRashi,
                            dropdownColor: cardBg,
                            style: TextStyle(color: textColor),
                            decoration: InputDecoration(
                              labelText: isHindi ? 'वर की राशि (Boy Zodiac Sign)' : 'Boy Zodiac Sign (Rashi)',
                              labelStyle: TextStyle(color: subColor),
                              filled: true,
                              fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            items: RashiType.values.map((r) {
                              return DropdownMenuItem(value: r, child: Text('${r.symbol} ${r.nameEnglish}'));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) _controller.setBoyRashi(val);
                            },
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<RashiType>(
                            value: _controller.girlRashi,
                            dropdownColor: cardBg,
                            style: TextStyle(color: textColor),
                            decoration: InputDecoration(
                              labelText: isHindi ? 'वधू की राशि (Girl Zodiac Sign)' : 'Girl Zodiac Sign (Rashi)',
                              labelStyle: TextStyle(color: subColor),
                              filled: true,
                              fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            items: RashiType.values.map((r) {
                              return DropdownMenuItem(value: r, child: Text('${r.symbol} ${r.nameEnglish}'));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) _controller.setGirlRashi(val);
                            },
                          ),
                        ],
                      ),
                    ),
                    ),
                    const SizedBox(height: 16),

                    if (_controller.matchResult != null) ...[
                      Card(
                        color: cardBg,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: accentColor.withValues(alpha: 0.4)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Text(
                                isHindi ? 'मिलान परिणाम सारांश' : 'Compatibility Match Summary',
                                style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '${_controller.matchResult!.totalScore}',
                                    style: const TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.bold,
                                      color: accentColor,
                                    ),
                                  ),
                                  const Text(
                                    ' / 36 Points',
                                    style: TextStyle(fontSize: 18, color: Color(0xFF94A3B8)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                isHindi ? _controller.matchResult!.verdictHindi : _controller.matchResult!.verdictEnglish,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF10B981),
                                  fontSize: 14,
                                ),
                              ),
                              const Divider(height: 24),
                              _buildScoreRow('Varna (वर्ण)', _controller.matchResult!.varnaScore, 1),
                              _buildScoreRow('Vashya (वश्य)', _controller.matchResult!.vashyaScore, 2),
                              _buildScoreRow('Tara (तारा)', _controller.matchResult!.taraScore, 3),
                              _buildScoreRow('Yoni (योनि)', _controller.matchResult!.yoniScore, 4),
                              _buildScoreRow('Maitri (मैत्री)', _controller.matchResult!.maitriScore, 5),
                              _buildScoreRow('Gana (गण)', _controller.matchResult!.ganaScore, 6),
                              _buildScoreRow('Bhakoot (भकूट)', _controller.matchResult!.bhakootScore, 7),
                              _buildScoreRow('Nadi (नाड़ी)', _controller.matchResult!.nadiScore, 8),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Tab 4: Panchang (Tithi, Nakshatra, Yoga, Karana, Vaara)
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: accentColor.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(LucideIcons.calendar, color: accentColor, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isHindi ? 'आज का पंचांग (Today\'s Panchang)' : "Today's Panchang",
                                  style: TextStyle(
                                    color: textColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                if (_controller.panchang != null)
                                  Text(
                                    isHindi
                                        ? 'दिल्ली, भारत (IST +5:30)'
                                        : 'Delhi, India (IST +5:30)',
                                    style: TextStyle(color: subColor, fontSize: 11),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (_controller.panchang != null) ...[
                      _panchangRow(isDark, 'Vaara (वार)', _controller.panchang!.vaara.nameHindi,
                          _controller.panchang!.vaara.nameEnglish, LucideIcons.sun),
                      const SizedBox(height: 10),
                      _panchangRow(isDark, 'Tithi (तिथि)', _controller.panchang!.tithi.nameHindi,
                          _controller.panchang!.tithi.nameEnglish, LucideIcons.moon),
                      const SizedBox(height: 10),
                      _panchangRow(isDark, 'Nakshatra (नक्षत्र)',
                          '${_controller.panchang!.nakshatra.nameHindi} (पद ${_controller.panchang!.nakshatra.pada})',
                          '${_controller.panchang!.nakshatra.nameEnglish} (Pada ${_controller.panchang!.nakshatra.pada})',
                          LucideIcons.star),
                      const SizedBox(height: 10),
                      _panchangRow(isDark, 'Yoga (योग)', _controller.panchang!.yoga.nameHindi,
                          _controller.panchang!.yoga.nameEnglish, LucideIcons.link),
                      const SizedBox(height: 10),
                      _panchangRow(isDark, 'Karana (करण)', _controller.panchang!.karana.nameHindi,
                          _controller.panchang!.karana.nameEnglish, LucideIcons.plus),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: subColor.withValues(alpha: 0.2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isHindi ? 'सूर्योदय / सूर्यास्त' : 'Sunrise / Sunset',
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _panchangTimeCell(
                                    isDark,
                                    isHindi ? 'सूर्योदय' : 'Sunrise',
                                    _controller.panchang!.sunrise,
                                  ),
                                ),
                                Expanded(
                                  child: _panchangTimeCell(
                                    isDark,
                                    isHindi ? 'सूर्यास्त' : 'Sunset',
                                    _controller.panchang!.sunset,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildScoreRow(String name, double score, double max) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: const TextStyle(fontSize: 13)),
          Text('$score / $max', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFFF59E0B))),
        ],
      ),
    );
  }

  Widget _panchangRow(bool isDark, String label, String hindi, String english, IconData icon) {
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const accentColor = Color(0xFFF59E0B);

    return Card(
      color: cardBg,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: subColor.withValues(alpha: 0.2)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(icon, color: accentColor, size: 20),
        title: Text(hindi, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(english, style: TextStyle(color: subColor, fontSize: 12)),
      ),
    );
  }

  Widget _panchangTimeCell(bool isDark, String label, DateTime time) {
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: subColor, fontSize: 11)),
        const SizedBox(height: 4),
        Text(
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor),
        ),
      ],
    );
  }
}
