%% ========================================================================
% كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (MATLAB R2026b)
% الفصل الخامس: فترات الثقة، اختبارات الفرضيات، وحزاما التنبؤ (المتوسط مقابل الإفرادي)
%% ========================================================================
clear; clc; close all;

T = table([20;40;30;10;50;70;60], [4.5;6.5;5.0;4.0;7.0;8.0;7.0], VariableNames=["X","Y"]);
mdl = fitlm(T, "Y ~ X");

% 1. فترات الثقة 90% و95% و99% للمعاملات
CI90 = coefCI(mdl, 0.10);
CI95 = coefCI(mdl, 0.05);
CI99 = coefCI(mdl, 0.01);
disp("فترات الثقة 95% للمعاملات [الحد الأدنى, الحد الأعلى]:"); disp(CI95);

% 2. جدول ANOVA واختبار F الكلي
disp(anova(mdl, "summary"));

% 3. اختبار فرضية خطية خاصة (مثل H0: beta1 = 0.08) بدالة coefTest
[p_wald, F_wald] = coefTest(mdl, [0, 1], 0.08);
fprintf("اختبار H0: beta1 = 0.08 => F = %.4f, p-value = %.4f\n", F_wald, p_wald);

% 4. التمييز الدقيق عند X0 = 55: متوسط (curve) مقابل إفرادي (observation)
T0 = table(55, VariableNames="X");
[y0_m, ci_mean] = predict(mdl, T0, "Prediction","curve",       "Alpha",0.05);
[y0_i, pi_ind]  = predict(mdl, T0, "Prediction","observation", "Alpha",0.05);

% استخراج الخطأ المعياري واختبار ادّعاء 7.5 طن (اختبار جانب واحد 5%، الحرجة t = 2.015)
df = mdl.DFE;                               % درجات الحرية = 5
t95 = tinv(0.975, df);                      % 2.5706
se_mean = (ci_mean(2) - y0_m) / t95;        % 0.1646
se_ind  = (pi_ind(2)  - y0_i) / t95;        % 0.3854
t_mean  = (y0_m - 7.5) / se_mean;           % -2.9286
t_ind   = (y0_i - 7.5) / se_ind;            % -1.2510

fprintf("\n=== عند X0 = 55 مقابل ادّعاء 7.5 طن ===\n");
fprintf("متوسط (شركة السماد):  Yhat=%.4f | SE=%.4f | CI95=[%.4f, %.4f] | t=%.4f\n", ...
        y0_m, se_mean, ci_mean(1), ci_mean(2), t_mean);
fprintf("إفرادي (قطعة واحدة): Yhat=%.4f | SE=%.4f | PI95=[%.4f, %.4f] | t=%.4f\n", ...
        y0_i, se_ind,  pi_ind(1),  pi_ind(2),  t_ind);

% 5. رسم حزامي الثقة والتنبؤ (أضيق عند الوسط Xbar = 40 وأوسع بالابتعاد عنه)
xg = table((10:90)', VariableNames="X");
[yf, ci_g] = predict(mdl, xg, "Prediction","curve");
[~,  pi_g] = predict(mdl, xg, "Prediction","observation");

figure("Color","w");
plot(xg.X, yf, "k-", "LineWidth", 2); hold on;
plot(xg.X, ci_g, "b--", "LineWidth", 1.5);
plot(xg.X, pi_g, "r:",  "LineWidth", 1.8);
scatter(T.X, T.Y, 65, "filled", "MarkerFaceColor",[0.11 0.21 0.36]);
scatter(55, 7.5, 90, "filled", "MarkerFaceColor",[0.73 0.11 0.11]);
grid on; xlabel("كمية السماد X"); ylabel("المحصول Y");
legend("خط الانحدار","حدود المتوسط 95% (أدنى)","حدود المتوسط 95% (أعلى)", ...
       "حدود الإفرادي 95% (أدنى)","حدود الإفرادي 95% (أعلى)","المشاهدات","ادّعاء 7.5 طن", ...
       "Location","northwest");
title("حزاما الثقة 95%: القيمة المتوسطة (أضيق) مقابل الإفرادية (أوسع)");
