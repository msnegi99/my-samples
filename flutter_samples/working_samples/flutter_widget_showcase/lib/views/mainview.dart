import 'package:flutter/material.dart';
import 'package:flutter_widget_showcase/data/sample_data/card_data.dart';
import 'package:flutter_widget_showcase/data/sample_data/dock_item_data.dart';
import 'package:flutter_widget_showcase/data/sample_data/multi_lang_data.dart';
import 'package:flutter_widget_showcase/data/sample_data/priority_task_data.dart';
import 'package:flutter_widget_showcase/utils/color_palette/color_palette.dart';
import 'package:flutter_widget_showcase/widgets/button/outline_icon_group_button.dart';
import 'package:flutter_widget_showcase/widgets/button/underline_icon_button.dart';
import 'package:flutter_widget_showcase/widgets/circular_progress_bar.dart';
import 'package:flutter_widget_showcase/widgets/codesnippet_viewer.dart';
import 'package:flutter_widget_showcase/widgets/customizable_badge.dart';
import 'package:flutter_widget_showcase/widgets/dashboard/completion_progress_card.dart';
import 'package:flutter_widget_showcase/widgets/dashboard/dashboard_hero_banner.dart';
import 'package:flutter_widget_showcase/widgets/dashboard/priority_task_card.dart';
import 'package:flutter_widget_showcase/widgets/dashboard/simple_status_tag_card.dart';
import 'package:flutter_widget_showcase/widgets/digital_clock.dart';
import 'package:flutter_widget_showcase/widgets/dock/dock_row.dart';
import 'package:flutter_widget_showcase/widgets/button/glow_button.dart';
import 'package:flutter_widget_showcase/widgets/hero_banner_card.dart';
import 'package:flutter_widget_showcase/widgets/customizable_calendar.dart';
import 'package:flutter_widget_showcase/widgets/button/matte_elevated_button.dart';
import 'package:flutter_widget_showcase/widgets/minimal_search_bar.dart';
import 'package:flutter_widget_showcase/widgets/music_list_item_row.dart';
import 'package:flutter_widget_showcase/widgets/neumorphic_icon_toggle.dart';
import 'package:flutter_widget_showcase/widgets/neumorphic_slide_button.dart';
import 'package:flutter_widget_showcase/widgets/showcase_card.dart';
import 'package:flutter_widget_showcase/widgets/sticky_note_card.dart';
import 'package:flutter_widget_showcase/widgets/themed_info_card.dart';
import 'package:flutter_widget_showcase/widgets/vertical_text_rotator.dart';
import 'package:flutter_widget_showcase/widgets/voice_chat_profile_row.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  DateTime _currentMonth = DateTime.now();
  DateTime? _selectedDay = DateTime.now();

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 40.0, bottom: 20.0),
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.headlineSmall?.copyWith(letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildShowcaseModule(String title, Widget widget) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, title),
        const SizedBox(height: 20),
        Center(child: widget),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Custom Widget Showcase')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1000),
              padding: const EdgeInsets.all(36.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  _buildShowcaseModule(
                    'Buttons and Interactive Controls',
                    Wrap(
                      spacing: 30.0,
                      runSpacing: 30.0,
                      alignment: WrapAlignment.center,
                      children: [
                        Column(
                          children: [
                            Text(
                              'Matte Button',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 10),
                            MatteElevatedButton(
                              borderRadius: 12.0,
                              elevation: 4.0,
                              foregroundColor: colorScheme.onPrimary,
                              surfaceColor: colorScheme.primary,
                              onPressed: () {},
                              text: 'Matte Button',
                              width: 180,
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Text(
                              'Glow Button',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 10),
                            GlowButton(
                              buttonText: 'Glow Button',
                              buttonColor: ColorPalette.accentPalette[3],
                              textStyle: theme.textTheme.labelLarge!.copyWith(
                                color: colorScheme.onPrimary,
                              ),
                              onPressed: () {},
                              width: 180,
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Text(
                              'Underline Icon Button',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 10),
                            UnderlineIconButton(
                              baseColor: colorScheme.primary,
                              hoverColor: colorScheme.primary.withValues(
                                alpha: 0.8,
                              ),
                              icon: Icons.link,
                              text: 'Underline Button',
                              onPressed: () {},
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Text(
                              'Outline Icon Group Button',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 10),
                            OutlineIconGroupButton(
                              icon: Icons.star,
                              label: 'Star',
                              isSelected: true,
                              onTap: () {},
                              primaryColor: Colors.amber.shade400,
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Text(
                              'Neumorphic Slide',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 10),
                            NeumorphicSlideButton(
                              leftIcon: Icons.lock_open,
                              rightIcon: Icons.lock,
                              initialValue: false,
                              onChanged: (value) {},
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Text(
                              'Neumorphic Icon Toggle',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                NeumorphicIconToggle(
                                  initialValue: true,
                                  onChanged: (value) {},
                                ),
                                const SizedBox(width: 10),
                                NeumorphicIconToggle(
                                  activeIcon: Icons.volume_up,
                                  inactiveIcon: Icons.volume_down_outlined,
                                  initialValue: true,
                                  activeColor: colorScheme.primary,
                                  onChanged: (value) {},
                                ),
                              ],
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Text(
                              'Customizable Badge',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CustomizableBadge(
                                  icon: Icons.star,
                                  backgroundColor: colorScheme.primary,
                                ),
                                const SizedBox(width: 10),
                                CustomizableBadge(
                                  icon: Icons.favorite,
                                  backgroundColor:
                                      ColorPalette.accentPalette[3],
                                ),
                                const SizedBox(width: 10),
                                CustomizableBadge(
                                  icon: Icons.notifications,
                                  backgroundColor: Colors.orange.shade800,
                                ),
                                const SizedBox(width: 10),
                                CustomizableBadge(
                                  icon: Icons.settings,
                                  backgroundColor: Colors.green.shade600,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _buildShowcaseModule(
                    'Row Layouts and Components',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 20),
                        Text(
                          'Customizable Music Row',
                          style: theme.textTheme.titleMedium,
                        ),
                        MusicListItemRow(
                          trailingIcon: Icons.pause_circle,
                          imageUrl: 'https://picsum.photos/id/11/100/100',
                          title: 'Bohemian Rhapsody (Live)',
                          artist: 'Queen',
                          isPlaying: true,
                          onTap: () {},
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Voice Chat Profile Row',
                          style: theme.textTheme.titleMedium,
                        ),
                        VoiceChatProfileRow(
                          imageUrl: 'https://picsum.photos/id/64/100/100',
                          username: '! Sezar | Streaming',
                          isInVoice: true,
                          isStreaming: true,
                          usernameColor: colorScheme.primary,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Dock Row Component',
                          style: theme.textTheme.titleMedium,
                        ),
                        Center(
                          child: DockRow(
                            items: dockItemData(theme, colorScheme),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildShowcaseModule(
                    'Card Designs and Display Areas',
                    Wrap(
                      spacing: 20.0,
                      runSpacing: 20.0,
                      alignment: WrapAlignment.center,
                      children: [
                        ...cardData().map((data) {
                          return ThemedInfoCard(
                            title: data['title']!,
                            description: data['desc']!,
                            icon: data['icon']!,
                            themeColor: data['color']!,
                            tagLabel: data['tag'],
                            onTap: () {},
                          );
                        }),
                        StickyNoteCard(
                          childWidget: Text(
                            'This note showcases the basic code for the Matte Button.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey.shade800,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          title: 'Sticky Note Card',
                          noteColor: Colors.amber.shade200,
                          cardWidth: 180,
                          cardHeight: 180,
                        ),
                        ShowcaseCard(
                          widget: Text(
                            'Basic Showcase Container',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: colorScheme.onSurface,
                              fontSize: 16.0,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildShowcaseModule(
                    'Advanced Interactive Elements',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Minimal Search Bar',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        MinimalSearchBar(onChanged: (value) {}),
                        const SizedBox(height: 40),
                        Text(
                          'Hero Banner Card (Landing Page)',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        HeroBannerCard(
                          imageUrl:
                              'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=800&q=80',
                          title: 'Discover New Horizons',
                          subtitle:
                              'Explore the world with our curated travel guides.',
                          buttonText: 'Explore Now',
                          onButtonPressed: () {},
                          height: 300,
                          primaryColor: colorScheme.primary,
                        ),
                        const SizedBox(height: 40),
                        Text(
                          'Customizable Calendar',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: screenWidth * 0.9 > 600
                              ? 600
                              : screenWidth * 0.9,
                          child: CustomizableCalendar(
                            accentColor: colorScheme.primary,
                            backgroundColor: colorScheme.surface,
                            foregroundColor: colorScheme.onSurface,
                            initialDisplayMonth: _currentMonth,
                            selectedDay: _selectedDay,
                            onDaySelected: (day) {
                              setState(() {
                                _selectedDay = day;
                              });
                            },
                            onMonthChanged: (month) {
                              setState(() {
                                _currentMonth = month;
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 40),
                        Text(
                          'Code Snippet Viewer',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        CodeSnippetViewer(
                          code: multiLangData()['dart']!,
                          backgroundColor: colorScheme.surface,
                        ),
                        const SizedBox(height: 40),
                        Text(
                          'Digital Clock',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        DigitalClock(
                          backgroundColor: colorScheme.surface,
                          borderColor: colorScheme.primary,
                          textColor: colorScheme.onSurface,
                        ),
                        const SizedBox(height: 40),
                        Text(
                          'Vertical Text Rotator',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        VerticalTextRotator(
                          items: [
                            RotationItem(
                              text: 'Welcome to the Flutter Widget Showcase!',
                              content: Icon(
                                Icons.flutter_dash,
                                color: colorScheme.primary,
                                size: 32,
                              ),
                              backgroundColor: colorScheme.surface,
                              textColor: colorScheme.onSurface,
                            ),
                            RotationItem(
                              text: 'Explore a variety of custom widgets.',
                              content: Icon(
                                Icons.widgets,
                                color: ColorPalette.accentPalette[2],
                                size: 32,
                              ),
                              backgroundColor: colorScheme.surface,
                              textColor: colorScheme.onSurface,
                            ),
                            RotationItem(
                              text: 'Enhance your Flutter projects today.',
                              content: Icon(
                                Icons.upgrade,
                                color: ColorPalette.accentPalette[0],
                                size: 32,
                              ),
                              backgroundColor: colorScheme.surface,
                              textColor: colorScheme.onSurface,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _buildShowcaseModule(
                    'Custom Progress Bars',
                    Wrap(
                      spacing: 20.0,
                      runSpacing: 20.0,
                      alignment: WrapAlignment.center,
                      children: [
                        Text(
                          'Circular Progress Bar',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 40),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressBar(
                              value: 0.75,
                              size: 120,
                              progressBarColor: colorScheme.primary,
                              backgroundColor: colorScheme.surface,
                              displayValueColor: colorScheme.onSurface,
                              label: 'Loading',
                              labelColor: colorScheme.onSurface.withValues(
                                alpha: 0.7,
                              ),
                            ),
                            const SizedBox(width: 20),
                            CircularProgressBar(
                              value: 0.45,
                              size: 120,
                              progressBarColor: ColorPalette.accentPalette[3],
                              backgroundColor: colorScheme.surface,
                              displayValueColor: colorScheme.onSurface,
                              label: 'Progress',
                              labelColor: colorScheme.onSurface.withValues(
                                alpha: 0.7,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 40),
                        DashboardHeroBanner(
                          accentColor: colorScheme.primary,
                          endColor: colorScheme.primary.withValues(alpha: 0.7),
                          primaryTextColor: colorScheme.onPrimary,
                          startColor: colorScheme.primary,
                          statusTag: 'In Progress',
                          date: DateTime.now(),
                          taskCount: 5,
                        ),
                        CompletionProgressCard(
                          completedTasks: 3,
                          totalTasks: 5,
                          title: 'Project Completion',
                          icon: Icons.check_circle,
                          startColor: colorScheme.primary,
                          endColor: colorScheme.primary.withValues(alpha: 0.6),
                        ),
                        PriorityTaskCard(
                          tasks: getPriorityTaskCardList(),
                          accentColor: colorScheme.primary,
                          cardColor: colorScheme.surface,
                          primaryTextColor: colorScheme.onSurface,
                        ),
                        SimpleStatusTagCard(
                          status: 'In Progress',
                          detail: '6 tasks',
                          icon: Icons.bolt,
                          iconColor: Colors.amber.shade400,
                          cardColor: colorScheme.surface,
                          textColor: colorScheme.onSurface,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
