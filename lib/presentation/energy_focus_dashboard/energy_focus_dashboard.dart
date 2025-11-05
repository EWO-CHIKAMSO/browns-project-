import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/daily_checkin_widget.dart';
import './widgets/date_navigation_widget.dart';
import './widgets/energy_progress_widget.dart';
import './widgets/historical_timeline_widget.dart';
import './widgets/mood_slider_widget.dart';
import './widgets/wellness_chart_widget.dart';

/// Energy & Focus Dashboard screen for comprehensive wellness tracking
class EnergyFocusDashboard extends StatefulWidget {
  const EnergyFocusDashboard({super.key});

  @override
  State<EnergyFocusDashboard> createState() => _EnergyFocusDashboardState();
}

class _EnergyFocusDashboardState extends State<EnergyFocusDashboard>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  DateTime _selectedDate = DateTime.now();
  double _currentEnergyLevel = 75.0;
  double _currentMood = 4.0;
  bool _hasCheckedInToday = false;
  bool _isRefreshing = false;

  // Mock data for charts and historical entries
  final List<Map<String, dynamic>> _weeklyEnergyData = [
    {'label': 'Mon', 'value': 65},
    {'label': 'Tue', 'value': 78},
    {'label': 'Wed', 'value': 82},
    {'label': 'Thu', 'value': 71},
    {'label': 'Fri', 'value': 88},
    {'label': 'Sat', 'value': 92},
    {'label': 'Sun', 'value': 75},
  ];

  final List<Map<String, dynamic>> _monthlyFocusData = [
    {'label': 'Week 1', 'value': 72},
    {'label': 'Week 2', 'value': 85},
    {'label': 'Week 3', 'value': 79},
    {'label': 'Week 4', 'value': 91},
  ];

  final List<Map<String, dynamic>> _historicalEntries = [
    {
      'date': 'Oct 19, 2025',
      'energyLevel': 85.0,
      'mood': 4.0,
      'notes':
          'Great productive day! Completed all major tasks and felt energized throughout.',
    },
    {
      'date': 'Oct 18, 2025',
      'energyLevel': 72.0,
      'mood': 3.0,
      'notes':
          'Moderate energy levels. Had some challenges with focus in the afternoon.',
    },
    {
      'date': 'Oct 17, 2025',
      'energyLevel': 91.0,
      'mood': 5.0,
      'notes': 'Excellent day! Perfect work-life balance and high motivation.',
    },
    {
      'date': 'Oct 16, 2025',
      'energyLevel': 68.0,
      'mood': 3.0,
      'notes':
          'Lower energy due to poor sleep. Need to improve sleep schedule.',
    },
    {
      'date': 'Oct 15, 2025',
      'energyLevel': 79.0,
      'mood': 4.0,
      'notes':
          'Good recovery day. Took adequate breaks and practiced mindfulness.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadTodayData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadTodayData() {
    // Simulate loading today's data
    setState(() {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final selectedDay =
          DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);

      if (selectedDay == today) {
        _currentEnergyLevel = 75.0;
        _currentMood = 4.0;
        _hasCheckedInToday = false;
      } else {
        // Load historical data for selected date
        final entry = _historicalEntries.firstWhere(
          (entry) => entry['date'].toString().contains('${_selectedDate.day}'),
          orElse: () => {
            'energyLevel': 70.0,
            'mood': 3.0,
          },
        );
        _currentEnergyLevel = entry['energyLevel'] as double;
        _currentMood = entry['mood'] as double;
        _hasCheckedInToday = true;
      }
    });
  }

  Future<void> _refreshData() async {
    setState(() {
      _isRefreshing = true;
    });

    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 1));

    _loadTodayData();

    setState(() {
      _isRefreshing = false;
    });
  }

  void _updateEnergyLevel() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildEnergyUpdateModal(),
    );
  }

  void _onMoodChanged(double mood) {
    setState(() {
      _currentMood = mood;
    });
  }

  void _onDateChanged(DateTime date) {
    setState(() {
      _selectedDate = date;
    });
    _loadTodayData();
  }

  void _onTodayPressed() {
    setState(() {
      _selectedDate = DateTime.now();
    });
    _loadTodayData();
  }

  void _openDetailedLogging() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildDetailedLoggingModal(),
    );
  }

  void _openCheckinModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildCheckinModal(),
    );
  }

  void _editHistoricalEntry(Map<String, dynamic> entry) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildEditEntryModal(entry),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceVariant,
      body: Column(
        children: [
          // Sticky date navigation header
          SafeArea(
            bottom: false,
            child: DateNavigationWidget(
              selectedDate: _selectedDate,
              onDateChanged: _onDateChanged,
              onTodayPressed: _onTodayPressed,
            ),
          ),

          // Main content
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshData,
              color: AppTheme.primaryBlue,
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    SizedBox(height: 3.h),

                    // Energy progress indicator
                    EnergyProgressWidget(
                      energyLevel: _currentEnergyLevel,
                      onTap: _updateEnergyLevel,
                    ),

                    SizedBox(height: 4.h),

                    // Mood slider
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: MoodSliderWidget(
                        currentMood: _currentMood,
                        onMoodChanged: _onMoodChanged,
                      ),
                    ),

                    SizedBox(height: 4.h),

                    // Weekly energy chart
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: WellnessChartWidget(
                        chartType: 'line',
                        chartData: _weeklyEnergyData,
                        title: 'Weekly Energy Trends',
                      ),
                    ),

                    SizedBox(height: 4.h),

                    // Monthly focus chart
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: WellnessChartWidget(
                        chartType: 'bar',
                        chartData: _monthlyFocusData,
                        title: 'Monthly Focus Duration',
                      ),
                    ),

                    SizedBox(height: 4.h),

                    // Daily check-in card
                    DailyCheckinWidget(
                      hasCheckedInToday: _hasCheckedInToday,
                      onCheckinTap: _openCheckinModal,
                    ),

                    SizedBox(height: 4.h),

                    // Historical timeline
                    HistoricalTimelineWidget(
                      historicalData: _historicalEntries,
                      onEditEntry: _editHistoricalEntry,
                    ),

                    SizedBox(height: 10.h), // Bottom padding for FAB
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      // Floating action button for detailed logging
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openDetailedLogging,
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.lightTheme.colorScheme.surface,
        icon: CustomIconWidget(
          iconName: 'add',
          color: AppTheme.lightTheme.colorScheme.surface,
          size: 24,
        ),
        label: Text(
          'Log Entry',
          style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.surface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Bottom navigation
      bottomNavigationBar: CustomBottomBar.productivity(
        currentIndex: 3, // Energy & Focus Dashboard index
        context: context,
      ),
    );
  }

  Widget _buildEnergyUpdateModal() {
    double tempEnergyLevel = _currentEnergyLevel;

    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 12.w,
            height: 0.5.h,
            margin: EdgeInsets.symmetric(vertical: 2.h),
            decoration: BoxDecoration(
              color: AppTheme.borderSubtle,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Padding(
            padding: EdgeInsets.all(4.w),
            child: Column(
              children: [
                Text(
                  'Update Energy Level',
                  style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '${tempEnergyLevel.toInt()}%',
                  style: AppTheme.lightTheme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                SizedBox(height: 4.h),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppTheme.primaryBlue,
                    inactiveTrackColor: AppTheme.borderSubtle,
                    thumbColor: AppTheme.primaryBlue,
                    overlayColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 15),
                    trackHeight: 6,
                  ),
                  child: Slider(
                    value: tempEnergyLevel,
                    min: 0,
                    max: 100,
                    divisions: 20,
                    onChanged: (value) {
                      setState(() {
                        tempEnergyLevel = value;
                      });
                    },
                  ),
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _currentEnergyLevel = tempEnergyLevel;
                          });
                          Navigator.pop(context);
                        },
                        child: const Text('Update'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedLoggingModal() {
    double tempEnergy = _currentEnergyLevel;
    double tempFocus = 75.0;
    double tempStress = 30.0;
    double tempMotivation = 80.0;

    return Container(
      height: 80.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 12.w,
            height: 0.5.h,
            margin: EdgeInsets.symmetric(vertical: 2.h),
            decoration: BoxDecoration(
              color: AppTheme.borderSubtle,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Detailed Wellness Log',
                    style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),

                  SizedBox(height: 4.h),

                  // Energy slider
                  _buildMetricSlider('Energy Level', tempEnergy, (value) {
                    setState(() {
                      tempEnergy = value;
                    });
                  }),

                  SizedBox(height: 3.h),

                  // Focus slider
                  _buildMetricSlider('Focus Duration', tempFocus, (value) {
                    setState(() {
                      tempFocus = value;
                    });
                  }),

                  SizedBox(height: 3.h),

                  // Stress slider
                  _buildMetricSlider('Stress Level', tempStress, (value) {
                    setState(() {
                      tempStress = value;
                    });
                  }),

                  SizedBox(height: 3.h),

                  // Motivation slider
                  _buildMetricSlider('Motivation', tempMotivation, (value) {
                    setState(() {
                      tempMotivation = value;
                    });
                  }),

                  SizedBox(height: 4.h),

                  // Notes section
                  Text(
                    'Notes (Optional)',
                    style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),

                  SizedBox(height: 1.h),

                  TextField(
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'How was your day? Any insights or challenges?',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  SizedBox(height: 4.h),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _currentEnergyLevel = tempEnergy;
                            });
                            Navigator.pop(context);
                          },
                          child: const Text('Save Entry'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckinModal() {
    return Container(
      height: 70.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 12.w,
            height: 0.5.h,
            margin: EdgeInsets.symmetric(vertical: 2.h),
            decoration: BoxDecoration(
              color: AppTheme.borderSubtle,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily Wellness Check-in',
                    style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),

                  SizedBox(height: 1.h),

                  Text(
                    'Take a moment to reflect on your day and wellbeing.',
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),

                  SizedBox(height: 4.h),

                  // Sample check-in questions
                  _buildCheckinQuestion(
                    'How productive did you feel today?',
                    'trending_up',
                  ),

                  SizedBox(height: 3.h),

                  _buildCheckinQuestion(
                    'Did you take adequate breaks?',
                    'coffee',
                  ),

                  SizedBox(height: 3.h),

                  _buildCheckinQuestion(
                    'How was your work-life balance?',
                    'balance',
                  ),

                  SizedBox(height: 4.h),

                  // Complete check-in button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _hasCheckedInToday = true;
                        });
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 3.h),
                      ),
                      child: const Text('Complete Check-in'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditEntryModal(Map<String, dynamic> entry) {
    return Container(
      height: 60.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 12.w,
            height: 0.5.h,
            margin: EdgeInsets.symmetric(vertical: 2.h),
            decoration: BoxDecoration(
              color: AppTheme.borderSubtle,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Expanded(
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Edit Entry - ${entry['date']}',
                    style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Energy Level: ${(entry['energyLevel'] as double).toInt()}%',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Mood: ${_getMoodLabel(entry['mood'] as double)}',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  if (entry['notes'] != null) ...[
                    Text(
                      'Notes:',
                      style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      entry['notes'] as String,
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close'),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            // Open edit form
                          },
                          child: const Text('Edit'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricSlider(
      String label, double value, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            Text(
              '${value.toInt()}%',
              style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryBlue,
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppTheme.primaryBlue,
            inactiveTrackColor: AppTheme.borderSubtle,
            thumbColor: AppTheme.primaryBlue,
            overlayColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
            trackHeight: 4,
          ),
          child: Slider(
            value: value,
            min: 0,
            max: 100,
            divisions: 20,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildCheckinQuestion(String question, String iconName) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: AppTheme.primaryBlue,
            size: 24,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Text(
              question,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getMoodLabel(double mood) {
    switch (mood.round()) {
      case 1:
        return 'Very Low 😢';
      case 2:
        return 'Low 😔';
      case 3:
        return 'Neutral 😐';
      case 4:
        return 'Good 😊';
      case 5:
        return 'Excellent 😄';
      default:
        return 'Neutral 😐';
    }
  }
}
