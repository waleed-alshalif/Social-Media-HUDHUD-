import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/features/auth/presentation/view/signin_view.dart';
// import 'package:hudhud/features/home/presentation/view/main_view.dart';
import 'package:hudhud/features/on_boarding/domain/entites/onboarding_entity.dart';
import 'package:hudhud/features/on_boarding/presentation/view/widgets/indicator.dart';
import 'package:hudhud/features/on_boarding/presentation/view/widgets/onboarding_next_button.dart';
import 'package:hudhud/features/on_boarding/presentation/view/widgets/onboarding_page_view.dart';
import 'package:hudhud/features/on_boarding/presentation/view/widgets/skip.dart';

class OnBoardingViewBody extends StatefulWidget {
  const OnBoardingViewBody({super.key});

  @override
  State<OnBoardingViewBody> createState() => _OnBoardingViewBodyState();
}

class _OnBoardingViewBodyState extends State<OnBoardingViewBody> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  double get progress {
    return _currentPage / (_pagesData.length - 1);
  }

  final List<OnboardingEntity> _pagesData = [
    OnboardingEntity(
      index: 0,
      backgroundColor: (context) => AppColors.primaryBackground(context),
      text:
          'محادثات فورية، مجموعات، مكالمات صوتية ومرئية بجودة عالية كل ما تحتاجه للتواصل في مكان واحد',
    ),
    OnboardingEntity(
      index: 1,
      backgroundColor: (context) => AppColors.secondaryBackground(context),
      text: 'شارك صورك، وابقَ على اتصال مع أصدقائك بسهولة',
    ),
    OnboardingEntity(
      index: 2,
      backgroundColor: (context) => AppColors.borderColor(context),
      text: 'تجربة مستخدم فريدة وآمنة، صممت خصيصًا لأجلك',
    ),
  ];
  void _nextPage() {
    if (_currentPage < _pagesData.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacementNamed(context, SigninView.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: _pagesData[_currentPage].backgroundColor(context),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            SizedBox(height: size.height * 0.05),
            Skip(),
            SizedBox(height: size.height * 0.02),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pagesData.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) => OnboardingPageView(
                  index: _pagesData[index].index,
                  backgroundColor: _pagesData[_currentPage].backgroundColor(
                    context,
                  ),

                  text: _pagesData[index].text,
                ),
              ),
            ),
            Indicator(itemCount: _pagesData.length, currentIndex: _currentPage),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _nextPage,
              child: OnboardingNextButton(progress: progress),
            ),
            SizedBox(height: size.height * 0.04),
          ],
        ),
      ),
    );
  }
}
