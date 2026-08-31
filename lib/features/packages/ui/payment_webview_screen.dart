import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/features/packages/data/models/payment_result_model.dart';

/// شاشة تفتح بوابة XPay داخل الـ app وتراقب الـ return URL
/// لما تشوف الـ return URL بتقرأ JSON response وتعرض شاشة النتيجة
class PaymentWebViewScreen extends StatefulWidget {
  const PaymentWebViewScreen({
    super.key,
    required this.paymentUrl,
    required this.returnUrl,
  });

  /// الـ URL الخاص ببوابة XPay
  final String paymentUrl;

  /// الـ URL اللي هيرجعه XPay بعد العملية
  final String returnUrl;

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> with WidgetsBindingObserver {
  InAppWebViewController? _webViewController;
  bool _isLoading = true;
  int _loadingProgress = 0;
  bool _resultHandled = false;
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // عند العودة للتطبيق (Resumed)، نتأكد أن المتصفح لم يفقد التركيز أو الجلسة
    if (state == AppLifecycleState.resumed) {
      _webViewController?.resume();
    } else if (state == AppLifecycleState.paused) {
      _webViewController?.pause();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      
      child: Scaffold(
        backgroundColor: const Color(0xFFF9FAFB),
        appBar: _buildAppBar(context),
        body: Padding(
          padding: EdgeInsets.only(bottom: 60.h),
          child: Stack(
            children: [
              InAppWebView(
                initialUrlRequest: URLRequest(
                  url: WebUri(widget.paymentUrl),
                ),
                initialSettings: InAppWebViewSettings(
                  useShouldOverrideUrlLoading: true,
                  mediaPlaybackRequiresUserGesture: false,
                  allowsInlineMediaPlayback: true,
                  javaScriptEnabled: true,
                  javaScriptCanOpenWindowsAutomatically: true,
                  supportMultipleWindows: true,
                  domStorageEnabled: true,
                  databaseEnabled: true,
                  useOnLoadResource: true,
                  cacheEnabled: true,
                  clearCache: false,
                  useHybridComposition: true,
                  transparentBackground: true,
                  supportZoom: true,
                  thirdPartyCookiesEnabled: true,
                  mixedContentMode: MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
                  saveFormData: true,
                  allowFileAccessFromFileURLs: true,
                  allowUniversalAccessFromFileURLs: true,
                  userAgent:
                      'Mozilla/5.0 (Linux; Android 13; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Mobile Safari/537.36',
                ),
                onWebViewCreated: (controller) {
                  _webViewController = controller;
                },
                onLoadStart: (controller, url) {
                  if (!mounted) return;
                  setState(() => _isLoading = true);
                  _checkReturnUrl(controller, url?.toString());
                },
                onLoadStop: (controller, url) async {
                  if (!mounted) return;
                  setState(() => _isLoading = false);
                  await _checkReturnUrl(controller, url?.toString());
                  _injectCardPasteScript(controller);
                },
                onProgressChanged: (controller, progress) {
                  if (!mounted) return;
                  setState(() => _loadingProgress = progress);
                },
                shouldOverrideUrlLoading: (controller, navigationAction) async {
                  final url = navigationAction.request.url?.toString() ?? '';
                  if (_isReturnUrl(url)) {
                    return NavigationActionPolicy.ALLOW;
                  }
                  return NavigationActionPolicy.ALLOW;
                },
                onReceivedError: (controller, request, error) {
                  if (request.isForMainFrame ?? false) {
                    setState(() {
                      _hasError = true;
                      _isLoading = false;
                      _errorMessage = error.description;
                    });
                  }
                },
                onReceivedHttpError: (controller, request, errorResponse) {
                  if (request.isForMainFrame ?? false) {
                    setState(() {
                      _hasError = true;
                      _isLoading = false;
                      _errorMessage = 'Http Error: ${errorResponse.statusCode}';
                    });
                  }
                },
              ),
          
              // Progress bar
              if (_isLoading)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(
                    value: _loadingProgress / 100,
                    backgroundColor: Colors.transparent,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.primaryColor,
                    ),
                    minHeight: 3,
                  ),
                ),
          
              // Error overlay
              if (_hasError) _buildErrorView(),
              SizedBox(height: 60.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Positioned.fill(
      child: Container(
        color: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 30.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 80.sp,
              color: AppColors.errorColor.withValues(alpha: 0.6),
            ),
            SizedBox(height: 24.h),
            Text(
              'عذراً، فشل الاتصال ببوابة الدفع',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimaryColor,
                fontFamily: 'Cairo',
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              'يرجى التأكد من اتصالك بالإنترنت والمحاولة مرة أخرى. \n الخطأ: $_errorMessage',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.textSecondaryColor,
                fontFamily: 'Cairo',
              ),
            ),
            SizedBox(height: 32.h),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _hasError = false;
                  _isLoading = true;
                  _loadingProgress = 0;
                });
                _webViewController?.reload();
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
                padding:
                    EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                textStyle: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      title: Column(
        children: [
          Text(
            'بوابة الدفع الآمنة',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimaryColor,
              fontFamily: 'Cairo',
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock, size: 11, color: AppColors.successColor),
              SizedBox(width: 4.w),
              Text(
                'XPay Secure',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: AppColors.successColor,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
        ],
      ),
      leading: IconButton(
        icon: const Icon(
          Icons.close,
          color: AppColors.textPrimaryColor,
        ),
        onPressed: () => _showExitConfirmation(context),
      ),
    );
  }

  bool _isReturnUrl(String? url) {
    if (url == null) return false;
    final lowerUrl = url.toLowerCase();
    return lowerUrl.contains('xpay/response') ||
        url.startsWith(widget.returnUrl.replaceAll(r'$', ''));
  }

  Future<void> _checkReturnUrl(
    InAppWebViewController controller,
    String? url,
  ) async {
    if (_resultHandled) return;
    if (!_isReturnUrl(url)) return;

    _resultHandled = true;

    // انتظر قليلاً عشان الصفحة تكمّل تحميلها
    await Future.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;

    try {
      // اقرأ content الصفحة
      final bodyHtml = await controller.evaluateJavascript(
        source: 'document.body.innerText',
      );

      PaymentResultModel result;

      if (bodyHtml != null && bodyHtml.toString().length > 5) {
        String rawText = bodyHtml.toString().trim();
        
        // محاولة استخراج الـ JSON باستخدام Regex في حالة وجود نصوص أو Tags حوله
        final RegExp jsonRegex = RegExp(r'\{.*\}', dotAll: true);
        final match = jsonRegex.firstMatch(rawText);
        
        if (match != null) {
          rawText = match.group(0)!;
        }

        try {
          final Map<String, dynamic> json = jsonDecode(rawText);
          result = PaymentResultModel.fromJson(json);
        } catch (_) {
          // لو مش JSON نفترض نجاح بناءً على الـ URL أو وجود كلمة success/true
          final bool looksSuccess = url?.contains('success') == true ||
              url?.contains('approved') == true ||
              rawText.contains('"status":"true"') ||
              rawText.contains('"status":true');
              
          result = PaymentResultModel(
            isSuccess: looksSuccess,
            message: looksSuccess
                ? 'تمت عملية الدفع بنجاح'
                : 'فشلت عملية الدفع أو تم إلغاؤها',
          );
        }
      } else {
        result = const PaymentResultModel(
          isSuccess: false,
          message: 'فشلت عملية الدفع أو تم إلغاؤها',
        );
      }

      if (!mounted) return;

      // انتقل لشاشة النتيجة
      Navigator.of(context).pushReplacementNamed(
        RoutesName.paymentResultScreen,
        arguments: result,
      );
    } catch (e) {
      if (!mounted) return;
      // في حالة فشل قراءة الـ response
      Navigator.of(context).pushReplacementNamed(
        RoutesName.paymentResultScreen,
        arguments: const PaymentResultModel(
          isSuccess: false,
          message: 'تعذر التحقق من نتيجة الدفع. يرجى مراجعة سجل معاملاتك.',
        ),
      );
    }
  }

  void _showExitConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          title: const Text(
            'إلغاء الدفع؟',
            style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'هل تريد الخروج من صفحة الدفع؟ لن يتم خصم أي مبلغ إذا لم تكمل عملية الدفع.',
            style: TextStyle(fontFamily: 'Cairo'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'متابعة الدفع',
                style: TextStyle(
                  color: AppColors.primaryColor,
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: const Text(
                'إلغاء',
                style: TextStyle(
                  color: Colors.grey,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// سكربت JS لاكتشاف عملية الـ Paste وتوزيع رقم الفيزا على الحقول المقسمة
  void _injectCardPasteScript(InAppWebViewController controller) {
    const String script = """
      (function() {
        document.addEventListener('paste', function(e) {
          var target = e.target;
          if (target.tagName.toLowerCase() === 'input' && 
             (target.type === 'text' || target.type === 'number' || target.type === 'tel')) {
            
            var pastedData = (e.clipboardData || window.clipboardData).getData('text');
            pastedData = pastedData.replace(/\\D/g, ''); 
            
            if (pastedData.length >= 15) {
              e.preventDefault(); 
              
              var allInputs = Array.from(document.querySelectorAll('input'));
              var cardInputs = allInputs.filter(function(input) {
                return input.type === 'text' || input.type === 'number' || input.type === 'tel';
              });
              
              var startIndex = cardInputs.indexOf(target);
              
              if (startIndex !== -1) {
                for (var i = 0; i < pastedData.length; i += 4) {
                  var chunk = pastedData.substring(i, i + 4);
                  var currentInput = cardInputs[startIndex + (i/4)];
                  if (currentInput) {
                    currentInput.value = chunk;
                    currentInput.dispatchEvent(new Event('input', { bubbles: true }));
                    currentInput.dispatchEvent(new Event('change', { bubbles: true }));
                    if (chunk.length === 4 && cardInputs[startIndex + (i/4) + 1]) {
                       cardInputs[startIndex + (i/4) + 1].focus();
                    }
                  }
                }
              }
            }
          }
        }, true);
      })();
    """;
    controller.evaluateJavascript(source: script);
  }
}
