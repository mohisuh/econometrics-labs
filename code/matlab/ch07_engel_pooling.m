%% ========================================================================
% كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (MATLAB R2026b)
% الفصل السابع: منحنى إنجل، اختبار قانون إنجل، ودمج البيانات بطريقة ستون
%% ========================================================================
clear; clc;

T = readtable("data_ch07_engel.xlsx");
T.lnF = log(T.FOOD);
T.lnY = log(T.INC);
T.lnN = log(T.HHSIZE);

% 1. تقدير منحنى إنجل الكامل + نموذج ناقص (حذف حجم الأسرة lnN لرصد التحيز)
mdl_engel  = fitlm(T, "lnF ~ lnY + lnN + D_RURAL");
mdl_noSize = fitlm(T, "lnF ~ lnY + D_RURAL");
disp(mdl_engel);

% 2. حساب أخطاء White HC1 الحصينة للبيانات المقطعية
X = [ones(height(T),1), T.lnY, T.lnN, T.D_RURAL];
e = mdl_engel.Residuals.Raw;
n = height(T); k = size(X, 2);
XtX_inv = (X' * X) \ eye(k);
V_w = (n / (n - k)) * XtX_inv * (X' * diag(e.^2) * X) * XtX_inv;
se_w = sqrt(diag(V_w));

% 3. اختبار قانون إنجل (H0: beta1 = 1 مقابل H1: beta1 < 1)
b1_cs = mdl_engel.Coefficients.Estimate("lnY");
t_engel_robust = (b1_cs - 1) / se_w(2);
p_engel_1sided = tcdf(t_engel_robust, n - k);       % اختبار جانب أيسر (beta1 < 1)
[p_wald_ols, F_wald_ols] = coefTest(mdl_engel, [0 1 0 0], 1);

rural_pct = 100 * (exp(mdl_engel.Coefficients.Estimate("D_RURAL")) - 1);
fprintf("المرونة الدخلية المقطعية = %.4f (مع حذف lnN = %.4f)\n", ...
        b1_cs, mdl_noSize.Coefficients.Estimate("lnY"));
fprintf("اختبار قانون إنجل الحصين (H0: b1=1): t = %.3f | p (جانب واحد) = %.4f\n", ...
        t_engel_robust, p_engel_1sided);
fprintf("اختبار coefTest (OLS ذو جانبين): F = %.3f | p = %.4f\n", F_wald_ols, p_wald_ols);
fprintf("الفارق الحضري-الريفي الدقيق = %.2f%%\n\n", rural_pct);

% 4. تطبيق منهجية ريتشارد ستون: دمج المرونة المقطعية مع السلسلة الزمنية
Ts = readtable("data_ch07_ts.xlsx");
Ts.lnQ_adj = log(Ts.Q) - b1_cs * log(Ts.Y);         % إزالة أثر الدخل مسبقاً
Ts.lnP     = log(Ts.P_REL);
mdl_stone  = fitlm(Ts, "lnQ_adj ~ lnP");
disp(mdl_stone.Coefficients);
