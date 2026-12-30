%% ========================================================================
% كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (MATLAB R2026b)
% الفصل التاسع: جذر الوحدة (ADF)، الانحدار الزائف، التكامل المشترك (EG)، وECM
%% ========================================================================
clear; clc; close all;

T = readtable("data_ch09_ts.xlsx");
lnY = log(T.Y);
lnS = log(T.S);

% 1. اختبار جذر الوحدة ADF (Econometrics Toolbox)
% Model="TS" (قاطع واتجاه للمستوى)، Model="ARD" (قاطع فقط للفرق الأول)
[hY0, pY0, statY0] = adftest(lnY,       Model="TS",  Lags=1);
[hY1, pY1, statY1] = adftest(diff(lnY), Model="ARD", Lags=1);
[hS0, pS0, statS0] = adftest(lnS,       Model="TS",  Lags=1);
[hS1, pS1, statS1] = adftest(diff(lnS), Model="ARD", Lags=1);

ADF_Tab = table(["lnY (مستوى)";"ΔlnY (فرق1)";"lnS (مستوى)";"ΔlnS (فرق1)"], ...
    [statY0; statY1; statS0; statS1], [pY0; pY1; pS0; pS1], [hY0; hY1; hS0; hS1], ...
    VariableNames=["السلسلة","إحصائية_ADF","pValue","مستقرة_h"]);
disp(ADF_Tab);

% 2. معادلة الأجل الطويل وفحص قاعدة الانحدار الزائف (R2 > DW)
mdl_lr = fitlm(lnS, lnY, VarNames=["lnS","lnY"]);
e_eq   = mdl_lr.Residuals.Raw;
DW_lr  = sum(diff(e_eq).^2) / sum(e_eq.^2);
fprintf("معادلة الأجل الطويل: المرونة = %.4f | R2 = %.4f | DW = %.4f | إنذار R2>DW: %d\n", ...
        mdl_lr.Coefficients.Estimate("lnS"), mdl_lr.Rsquared.Ordinary, DW_lr, ...
        mdl_lr.Rsquared.Ordinary > DW_lr);

% 3. اختبار التكامل المشترك (Engle-Granger) بقيم MacKinnon الحرجة الصحيحة
[hEG, pEG, statEG, cValEG] = egcitest([lnY, lnS], Test="t1");
fprintf("اختبار إنجل-غرانجر للتكامل المشترك: stat = %.3f | cVal(5%%) = %.3f | p = %.4f | متكاملة(h) = %d\n\n", ...
        statEG, cValEG, pEG, hEG);

% 4. تقدير نموذج تصحيح الخطأ (ECM)
dY    = diff(lnY);
dS    = diff(lnS);
e_lag = e_eq(1:end-1);                      % حد تصحيح الخطأ المتباطئ e_{t-1}
mdl_ecm = fitlm([dS, e_lag], dY, VarNames=["d_lnS","e_lag","d_lnY"]);
disp(mdl_ecm);

% 5. رسم المسار الزمني للسلسلتين وبواقي التوازن (e_t)
figure("Color","w","Position",[100 100 920 370]);
tiledlayout(1, 2, "TileSpacing","compact");
nexttile; plot(T.YEAR, lnY, "-b", T.YEAR, lnS, "--g", "LineWidth", 1.8);
legend("lnY","lnS","Location","northwest"); grid on; title("مسار السلسلتين");
nexttile; plot(T.YEAR, e_eq, "-o", "Color",[0.90 0.32 0], "LineWidth", 1.5);
yline(0, "--k"); grid on; title("بواقي التوازن (e_t) — هل تستقر حول الصفر؟");
