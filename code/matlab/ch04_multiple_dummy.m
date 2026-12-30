%% ========================================================================
% كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (MATLAB R2026b)
% الفصل الرابع: الانحدار المتعدد، OVB، الصيغة اللوغاريتمية، والمتغير الصوري
%% ========================================================================
clear; clc;

T = readtable("data_ch04_imports.xlsx");

% 1. مقارنة تحيز المتغير المحذوف (انحدار ناقص مقابل متعدد كامل)
mdl_omitP = fitlm(T, "M ~ Y");
mdl_full  = fitlm(T, "M ~ Y + P");
fprintf("معامل Y (نموذج ناقص حذف P) = %.4f | (نموذج كامل) = %.4f\n", ...
        mdl_omitP.Coefficients.Estimate("Y"), mdl_full.Coefficients.Estimate("Y"));

% المرونات الدخلية والسعرية من النموذج الخطي عند الوسط الحسابي
elast_Y_lin = mdl_full.Coefficients.Estimate("Y") * (mean(T.Y) / mean(T.M));
elast_P_lin = mdl_full.Coefficients.Estimate("P") * (mean(T.P) / mean(T.M));
fprintf("المرونة الدخلية الخطية عند الوسط = %.4f | السعرية = %.4f\n", elast_Y_lin, elast_P_lin);

% 2. الصيغة اللوغاريتمية المزدوجة (Log-Log)
T.lnM = log(T.M);
T.lnY = log(T.Y);
T.lnP = log(T.P);
mdl_log = fitlm(T, "lnM ~ lnY + lnP");
disp(mdl_log);

% 3. المتغير الصوري (تغير القاطع + النسبة المئوية الدقيقة + حد التفاعل)
T.D_pol = double(T.YEAR >= 2018);          % متغير صوري 0/1
mdl_dummy = fitlm(T, "lnM ~ lnY + lnP + D_pol");
delta_hat = mdl_dummy.Coefficients.Estimate("D_pol");
exact_pct = 100 * (exp(delta_hat) - 1);    % الصيغة الدقيقة لـ Log-Lin
fprintf("معامل الصوري delta = %.4f => التغير النسبي الدقيق = %.2f%%\n", delta_hat, exact_pct);

% إدراج حد تفاعل (تغيّر القاطع والميل معاً) عبر صيغة Wilkinson المدمجة:
mdl_inter = fitlm(T, "lnM ~ lnY * D_pol + lnP");
disp(mdl_inter.Coefficients);
