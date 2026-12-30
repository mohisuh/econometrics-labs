%% ========================================================================
% كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (MATLAB R2026b)
% الفصل الثامن: دالة إنتاج كوب-دوغلاس، ثبات غلة الحجم، البطالة المقنعة، ورسم MP_L
%% ========================================================================
clear; clc; close all;

T = readtable("data_ch08_prod.xlsx");
T.lnQ = log(T.Q); T.lnL = log(T.L); T.lnK = log(T.K);
T.t   = (1:height(T))';

% 1. المقارنة بين إهمال الزمن t وإدراجه (لرصد تحيز إغفال التقدم التقني)
mdl_notrend = fitlm(T, "lnQ ~ lnL + lnK");
mdl_cd      = fitlm(T, "lnQ ~ lnL + lnK + t");
disp(mdl_cd);

b0    = mdl_cd.Coefficients.Estimate("(Intercept)");
alpha = mdl_cd.Coefficients.Estimate("lnL");
beta  = mdl_cd.Coefficients.Estimate("lnK");
gamma = mdl_cd.Coefficients.Estimate("t");

% 2. اختبار ثبات غلة الحجم (H0: alpha + beta = 1)
[p_rts, F_rts] = coefTest(mdl_cd, [0 1 1 0], 1);
rts_noT = mdl_notrend.Coefficients.Estimate("lnL") + mdl_notrend.Coefficients.Estimate("lnK");

fprintf("مجموع المرونات (مع t) = %.4f | (بدون t) = %.4f\n", alpha + beta, rts_noT);
fprintf("اختبار ثبات غلة الحجم (H0: a+b=1): F = %.3f | p = %.4f\n", F_rts, p_rts);
fprintf("معدل التقدم التقني السنوي (TFP) = %.2f%%\n", 100 * gamma);
fprintf("فحص البطالة المقنعة (lnL): alpha = %.4f | t = %.3f | p = %.4f\n", ...
        alpha, mdl_cd.Coefficients.tStat("lnL"), mdl_cd.Coefficients.pValue("lnL"));

% 3. رسم منحنى الإنتاجية الحدية للعمل MP_L عند متوسط رأس المال والزمن (fplot الحديث)
lnK_bar = mean(T.lnK);
t_bar   = mean(T.t);
mpL_fn  = @(L) alpha .* exp(b0 + alpha.*log(L) + beta*lnK_bar + gamma*t_bar) ./ L;

figure("Color","w");
fplot(mpL_fn, [min(T.L), max(T.L)], "LineWidth", 2.4, "Color", [0.18 0.49 0.20]);
hold on; yline(0, "--", "Color", [0.11 0.21 0.36]);
grid on; xlabel("وحدات العمل (L)"); ylabel("الإنتاجية الحدية للعمل (MP_L)");
title("منحنى الإنتاجية الحدية للعمل في دالة كوب-دوغلاس");
