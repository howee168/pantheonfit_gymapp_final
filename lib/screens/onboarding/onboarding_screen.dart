// lib/screens/onboarding/onboarding_screen.dart - COMPLETE FIXED VERSION
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OnboardingScreen extends StatefulWidget {
  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const int _minAge = 13;
  static const int _maxAge = 120;
  static const int _minHeightCm = 50;
  static const int _maxHeightCm = 300;
  static const int _minFeet = 3;
  static const int _maxFeet = 8;
  static const int _minWeightKg = 20;
  static const int _maxWeightKg = 500;
  static const int _minWeightLb = 44;
  static const int _maxWeightLb = 1102;

  int _selectedAge = 25;
  String _heightUnit = 'cm';
  int _selectedHeightCm = 170;
  int _selectedHeightFeet = 5;
  int _selectedHeightInches = 7;
  String _weightUnit = 'kg';
  int _selectedWeightKg = 70;
  int _selectedWeightLb = 154;

  late FixedExtentScrollController _ageScrollController;
  late FixedExtentScrollController _heightCmScrollController;
  late FixedExtentScrollController _heightFeetScrollController;
  late FixedExtentScrollController _heightInchesScrollController;
  late PageController _weightPageController;

  List<String> _selectedGoals = [];
  String _selectedLevel = 'Beginner';
  List<String> _selectedDays = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _ageScrollController = FixedExtentScrollController(initialItem: _selectedAge - _minAge);
    _heightCmScrollController = FixedExtentScrollController(initialItem: _selectedHeightCm - _minHeightCm);
    _heightFeetScrollController = FixedExtentScrollController(initialItem: _selectedHeightFeet - _minFeet);
    _heightInchesScrollController = FixedExtentScrollController(initialItem: _selectedHeightInches);
    _weightPageController = PageController(
      viewportFraction: 0.22,
      initialPage: _selectedWeightKg - _minWeightKg,
    );
  }

  final List<String> _goals = [
    'Lose Weight',
    'Build Muscle',
    'Get Stronger',
    'Improve Endurance',
    'Stay Healthy',
    'Increase Flexibility'
  ];

  final List<String> _levels = ['Beginner', 'Intermediate', 'Advanced'];
  final List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildProgressBar(),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: NeverScrollableScrollPhysics(),
                onPageChanged: (int page) {
                  setState(() => _currentPage = page);
                },
                children: [
                  _buildWelcomePage(),
                  _buildHealthDisclaimerPage(),
                  _buildAgePage(),
                  _buildHeightPage(),
                  _buildWeightPage(),
                  _buildGoalPage(),
                  _buildLevelPage(),
                  _buildSchedulePage(),
                ],
              ),
            ),
            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          Row(
            children: [
              if (_currentPage > 0)
                IconButton(
                  icon: Icon(Icons.arrow_back),
                  onPressed: () {
                    _pageController.previousPage(
                      duration: Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                )
              else
                SizedBox(width: 48),
              Expanded(
                child: LinearProgressIndicator(
                  value: (_currentPage + 1) / 8,
                  backgroundColor: isDark ? Colors.grey[700] : Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).primaryColor,
                  ),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Step ${_currentPage + 1} of 8',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomePage() {
    return Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.fitness_center, size: 100, color: Theme.of(context).primaryColor),
          SizedBox(height: 32),
          Text(
            'Welcome to PantheonFit',
            style: Theme.of(context).textTheme.headlineLarge,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16),
          Text(
            'Your personal fitness companion for tracking workouts, monitoring progress, and achieving your fitness goals',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 48),
          _buildFeatureItem(Icons.track_changes, 'Track Your Workouts'),
          SizedBox(height: 16),
          _buildFeatureItem(Icons.trending_up, 'Monitor Progress'),
          SizedBox(height: 16),
          _buildFeatureItem(Icons.emoji_events, 'Achieve Your Goals'),
        ],
      ),
    );
  }

  Widget _buildHealthDisclaimerPage() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 40),
          Center(
            child: Icon(Icons.health_and_safety, size: 80, color: Colors.orange),
          ),
          SizedBox(height: 24),
          Text(
            'Health & Safety Disclaimer',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24),
          _buildDisclaimerPoint(
            'Consult a Healthcare Provider',
            'Before starting any new exercise program, consult with your doctor or healthcare provider, especially if you have any pre-existing medical conditions.',
          ),
          SizedBox(height: 16),
          _buildDisclaimerPoint(
            'Listen to Your Body',
            'Stop exercising immediately if you experience pain, dizziness, shortness of breath, or any unusual symptoms.',
          ),
          SizedBox(height: 16),
          _buildDisclaimerPoint(
            'Proper Form First',
            'Always prioritize proper form over weight or repetitions to prevent injuries. Consider working with a certified trainer.',
          ),
          SizedBox(height: 16),
          _buildDisclaimerPoint(
            'Start Gradually',
            'Begin with appropriate intensity levels and progress gradually. Overtraining can lead to injuries.',
          ),
          SizedBox(height: 16),
          _buildDisclaimerPoint(
            'Not Medical Advice',
            'This app provides general fitness information only and is not a substitute for professional medical advice.',
          ),
          SizedBox(height: 24),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(isDark ? 0.2 : 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.warning, color: Colors.red),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'By continuing, you acknowledge that you have read and understood this disclaimer.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgePage() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            'How old are you?',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12),
          Text(
            'This helps us tailor your workout intensity',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 32),
          SizedBox(
            height: 200,
            child: CupertinoPicker(
              scrollController: _ageScrollController,
              itemExtent: 44,
              useMagnifier: true,
              magnification: 1.2,
              onSelectedItemChanged: (index) {
                setState(() {
                  _selectedAge = _minAge + index;
                });
              },
              children: [
                for (int i = _minAge; i <= _maxAge; i++)
                  Center(
                    child: Text(
                      '$i',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 8),
          Text('years', style: Theme.of(context).textTheme.bodyMedium),
          SizedBox(height: 24),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(isDark ? 0.2 : 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue, size: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Your age helps us recommend appropriate exercise intensity',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeightPage() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 32),
          Text(
            'What\'s your height?',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'Choose your preferred unit',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: 16),
          ToggleButtons(
            isSelected: [
              _heightUnit == 'cm',
              _heightUnit == 'ft',
            ],
            borderRadius: BorderRadius.circular(12),
            selectedColor: Colors.white,
            fillColor: Theme.of(context).primaryColor,
            color: Theme.of(context).textTheme.bodyLarge?.color,
            onPressed: (index) {
              setState(() {
                _heightUnit = index == 0 ? 'cm' : 'ft';
              });
            },
            children: const [
              Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('cm')),
              Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('ft')),
            ],
          ),
          SizedBox(height: 24),
          if (_heightUnit == 'cm')
            SizedBox(
              height: 200,
              child: CupertinoPicker(
                scrollController: _heightCmScrollController,
                itemExtent: 44,
                useMagnifier: true,
                magnification: 1.2,
                onSelectedItemChanged: (index) {
                  setState(() {
                    _selectedHeightCm = _minHeightCm + index;
                  });
                },
                children: [
                  for (int i = _minHeightCm; i <= _maxHeightCm; i++)
                    Center(
                      child: Text(
                        '$i',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                    ),
                ],
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 120,
                  height: 200,
                  child: CupertinoPicker(
                    scrollController: _heightFeetScrollController,
                    itemExtent: 44,
                    useMagnifier: true,
                    magnification: 1.2,
                    onSelectedItemChanged: (index) {
                      setState(() {
                        _selectedHeightFeet = _minFeet + index;
                      });
                    },
                    children: [
                      for (int f = _minFeet; f <= _maxFeet; f++)
                        Center(
                          child: Text(
                            '$f ft',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(width: 12),
                SizedBox(
                  width: 120,
                  height: 200,
                  child: CupertinoPicker(
                    scrollController: _heightInchesScrollController,
                    itemExtent: 44,
                    useMagnifier: true,
                    magnification: 1.2,
                    onSelectedItemChanged: (index) {
                      setState(() {
                        _selectedHeightInches = index;
                      });
                    },
                    children: [
                      for (int inch = 0; inch <= 11; inch++)
                        Center(
                          child: Text(
                            '$inch in',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          SizedBox(height: 8),
          Text(
            _heightUnit == 'cm' ? 'centimeters' : 'feet & inches',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: 24),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(isDark ? 0.2 : 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue, size: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Height helps us calculate your BMI and calorie needs',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeightPage() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final int min = _weightUnit == 'kg' ? _minWeightKg : _minWeightLb;
    final int max = _weightUnit == 'kg' ? _maxWeightKg : _maxWeightLb;
    int currentIndex = _weightUnit == 'kg'
        ? (_selectedWeightKg - _minWeightKg)
        : (_selectedWeightLb - _minWeightLb);

    return Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(height: 32),
          Text(
            'What\'s your weight?',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text('Choose your preferred unit', style: Theme.of(context).textTheme.bodyMedium),
          SizedBox(height: 16),
          ToggleButtons(
            isSelected: [
              _weightUnit == 'kg',
              _weightUnit == 'lb',
            ],
            borderRadius: BorderRadius.circular(12),
            selectedColor: Colors.white,
            fillColor: Theme.of(context).primaryColor,
            color: Theme.of(context).textTheme.bodyLarge?.color,
            onPressed: (index) {
              setState(() {
                _weightUnit = index == 0 ? 'kg' : 'lb';
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  final int page = _weightUnit == 'kg'
                      ? (_selectedWeightKg - _minWeightKg)
                      : (_selectedWeightLb - _minWeightLb);
                  if (_weightPageController.hasClients) {
                    _weightPageController.jumpToPage(page);
                  }
                });
              });
            },
            children: const [
              Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('kg')),
              Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('lb')),
            ],
          ),
          SizedBox(height: 24),
          SizedBox(
            height: 100,
            child: PageView.builder(
              controller: _weightPageController,
              onPageChanged: (index) {
                setState(() {
                  if (_weightUnit == 'kg') {
                    _selectedWeightKg = _minWeightKg + index;
                  } else {
                    _selectedWeightLb = _minWeightLb + index;
                  }
                });
              },
              itemCount: (max - min) + 1,
              padEnds: true,
              itemBuilder: (context, index) {
                final int value = min + index;
                final bool isSelected = index == currentIndex;
                return Center(
                  child: AnimatedDefaultTextStyle(
                    duration: Duration(milliseconds: 150),
                    style: TextStyle(
                      fontSize: isSelected ? 26 : 20,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected
                          ? Theme.of(context).primaryColor
                          : Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                    child: Text('$value $_weightUnit'),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 24),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(isDark ? 0.2 : 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue, size: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Track your progress over time with regular weigh-ins',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalPage() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 2),
          Text(
            'What are your fitness goals?',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          SizedBox(height: 8),
          Text(
            'Select one or more goals',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: 24),
          Expanded(
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.5,
              ),
              itemCount: _goals.length,
              itemBuilder: (context, index) {
                final goal = _goals[index];
                final isSelected = _selectedGoals.contains(goal);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedGoals.remove(goal);
                      } else {
                        _selectedGoals.add(goal);
                      }
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(context).primaryColor
                          : (isDark ? Colors.grey[800] : Colors.grey[200]),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? Theme.of(context).primaryColor
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isSelected)
                            Icon(
                              Icons.check_circle,
                              color: Colors.white,
                              size: 24,
                            ),
                          SizedBox(height: 8),
                          Text(
                            goal,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : Theme.of(context).textTheme.bodyLarge?.color,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelPage() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 40),
          Text(
            'What\'s your fitness level?',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          SizedBox(height: 8),
          Text(
            'Be honest - we\'ll adjust difficulty accordingly',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: 32),
          ..._levels.map((level) => Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: GestureDetector(
              onTap: () => setState(() => _selectedLevel = level),
              child: Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _selectedLevel == level
                      ? Theme.of(context).primaryColor
                      : (isDark ? Colors.grey[800] : Colors.grey[200]),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _selectedLevel == level
                        ? Theme.of(context).primaryColor
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _getLevelIcon(level),
                      color: _selectedLevel == level
                          ? Colors.white
                          : Theme.of(context).iconTheme.color,
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            level,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: _selectedLevel == level
                                  ? Colors.white
                                  : Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                          ),
                          Text(
                            _getLevelDescription(level),
                            style: TextStyle(
                              fontSize: 14,
                              color: _selectedLevel == level
                                  ? Colors.white.withOpacity(0.9)
                                  : Theme.of(context).textTheme.bodyMedium?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_selectedLevel == level)
                      Icon(
                        Icons.check_circle,
                        color: Colors.white,
                      ),
                  ],
                ),
              ),
            ),
          )).toList(),
        ],
      ),
    );
  }

  Widget _buildSchedulePage() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 34),
          Text(
            'Workout Schedule',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          SizedBox(height: 8),
          Text(
            'Select your preferred workout days',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: 32),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _days.map((day) {
              final isSelected = _selectedDays.contains(day);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      _selectedDays.remove(day);
                    } else {
                      _selectedDays.add(day);
                    }
                  });
                },
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Theme.of(context).primaryColor
                        : (isDark ? Colors.grey[800] : Colors.grey[200]),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? Theme.of(context).primaryColor
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isSelected)
                          Icon(
                            Icons.check_circle,
                            color: Colors.white,
                            size: 20,
                          ),
                        SizedBox(height: 4),
                        Text(
                          day,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Theme.of(context).textTheme.bodyLarge?.color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          SizedBox(height: 24),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(isDark ? 0.2 : 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.lightbulb_outline, color: Colors.blue),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'We recommend at least 3-4 workout days per week for best results.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    final isLastPage = _currentPage == 7;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: _isLoading ? null : () {
                if (isLastPage) {
                  _completeOnboarding();
                } else {
                  if (_validateCurrentPage()) {
                    _pageController.nextPage(
                      duration: Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
                  : Text(
                isLastPage ? 'Complete Setup' : 'Continue',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).primaryColor),
        SizedBox(width: 16),
        Text(text, style: Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }

  Widget _buildDisclaimerPoint(String title, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 4),
        Text(
          description,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  IconData _getLevelIcon(String level) {
    switch (level) {
      case 'Beginner':
        return Icons.directions_walk;
      case 'Intermediate':
        return Icons.directions_run;
      case 'Advanced':
        return Icons.bolt;
      default:
        return Icons.fitness_center;
    }
  }

  String _getLevelDescription(String level) {
    switch (level) {
      case 'Beginner':
        return 'Just starting out or returning after a break';
      case 'Intermediate':
        return 'Regular exercise routine, comfortable with basics';
      case 'Advanced':
        return 'Experienced with consistent training history';
      default:
        return '';
    }
  }

  bool _validateCurrentPage() {
    switch (_currentPage) {
      case 2: // Age
        return true;
      case 3: // Height
        final heightCm = _calculateHeightInCm();
        if (heightCm < _minHeightCm || heightCm > _maxHeightCm) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Please select a valid height (${_minHeightCm}-${_maxHeightCm} cm)')),
          );
          return false;
        }
        return true;
      case 4: // Weight
        final weightKg = _calculateWeightInKg();
        if (weightKg < _minWeightKg || weightKg > _maxWeightKg) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Please select a valid weight (${_minWeightKg}-${_maxWeightKg} kg)')),
          );
          return false;
        }
        return true;
      case 5: // Goal
        if (_selectedGoals.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Please select at least one fitness goal')),
          );
          return false;
        }
        return true;
      case 7: // Schedule
        if (_selectedDays.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Please select at least one workout day')),
          );
          return false;
        }
        return true;
      default:
        return true;
    }
  }

  Future<void> _completeOnboarding() async {
    setState(() => _isLoading = true);

    try {
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) throw Exception('No user logged in');

      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .update({
        'age': _selectedAge,
        'height': _calculateHeightInCm(),
        'weight': _calculateWeightInKg(),
        'fitnessGoals': _selectedGoals,
        'fitnessLevel': _selectedLevel,
        'preferredWorkoutDays': _selectedDays,
        'onboardingCompleted': true,
        'lastUpdated': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/dashboard');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  double _calculateHeightInCm() {
    if (_heightUnit == 'cm') {
      return _selectedHeightCm.toDouble();
    }
    final int totalInches = (_selectedHeightFeet * 12) + _selectedHeightInches;
    return totalInches * 2.54;
  }

  double _calculateWeightInKg() {
    if (_weightUnit == 'kg') {
      return _selectedWeightKg.toDouble();
    }
    return _selectedWeightLb / 2.20462;
  }

  @override
  void dispose() {
    _pageController.dispose();
    _ageScrollController.dispose();
    _heightCmScrollController.dispose();
    _heightFeetScrollController.dispose();
    _heightInchesScrollController.dispose();
    _weightPageController.dispose();
    super.dispose();
  }
}