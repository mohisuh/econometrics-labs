%% ========================================================================
% كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (MATLAB R2026b)
% الفصل السادس: التشخيص الكامل ومعالجة الأخطاء الحصينة (White وNewey-West HAC)
%% ========================================================================
clear; clc;

T = readtable("data_ch04_imports.xlsx");
T.lnM = log(T.M); T.lnY = log(T.Y); T.lnP = log(T.P);

mdl = fitlm(T, "lnM ~ lnY + lnP");
X_reg = [T.lnY, T.lnP];
X = [ones(height(T),1), X_reg];
e = mdl.Residuals.Raw;
yhat = mdl.Fitted;
n = height(T); k = size(X, 2);

% 1. معامل تضخم التباين (VIF) من مقلوب مصفوفة الارتباط
VIF = diag(inv(corrcoef(X_reg)));
disp(table(["lnY";"lnP"], VIF, VariableNames=["المتغير","VIF"]));

% 2. اختبار بريوش-باغان-غودفري (BPG) لعدم تجانس التباين
mdl_bpg = fitlm(X_reg, e.^2);
LM_bpg = n * mdl_bpg.Rsquared.Ordinary;
p_bpg  = 1 - chi2cdf(LM_bpg, size(X_reg, 2));

% 3. اختبار وايت (White) مع الحدود التربيعية والتقاطعية
Z_w = [X_reg, X_reg.^2, X_reg(:,1).*X_reg(:,2)];
mdl_w = fitlm(Z_w, e.^2);
LM_w = n * mdl_w.Rsquared.Ordinary;
p_w  = 1 - chi2cdf(LM_w, size(Z_w, 2));

% 4. اختبار بريوش-غودفري (LM) للارتباط الذاتي من الرتبة pLag = 2
pLag = 2;
eLag = zeros(n, pLag);
for j = 1:pLag
    eLag(j+1:end, j) = e(1:end-j);
end
mdl_lm = fitlm([X_reg, eLag], e);
LM_ar = n * mdl_lm.Rsquared.Ordinary;
p_ar  = 1 - chi2cdf(LM_ar, pLag);

% 5. اختبار رامزي (Ramsey RESET) لخطأ التخصيص بإضافة yhat^2
mdl_rst = fitlm([X_reg, yhat.^2], T.lnM);
[p_rst, F_rst] = coefTest(mdl_rst, [0 0 0 1], 0);

fprintf("BPG:   LM=%.3f (p=%.4f)\n", LM_bpg, p_bpg);
fprintf("White: LM=%.3f (p=%.4f)\n", LM_w, p_w);
fprintf("BG-LM: LM=%.3f (p=%.4f)\n", LM_ar, p_ar);
fprintf("RESET: F =%.3f (p=%.4f)\n\n", F_rst, p_rst);

% 6. المعالجة (المسار أ: بديل مصفوفي مباشر لا يحتاج Econometrics Toolbox)
XtX_inv = (X' * X) \ eye(k);
% (6أ) أخطاء White HC1 الحصينة لعدم التجانس:
meat_w = X' * diag(e.^2) * X;
V_white = (n / (n - k)) * XtX_inv * meat_w * XtX_inv;
SE_white = sqrt(diag(V_white));

% (6ب) أخطاء Newey-West HAC بنواة Bartlett وإبطاء L = 4:
L = 4;
S_hac = meat_w;
for lag = 1:L
    w_lag = 1 - lag / (L + 1);
    G = X(lag+1:end,:)' * diag(e(lag+1:end).*e(1:end-lag)) * X(1:end-lag,:);
    S_hac = S_hac + w_lag * (G + G');
end
V_hac = (n / (n - k)) * XtX_inv * S_hac * XtX_inv;
SE_hac = sqrt(diag(V_hac));

b = mdl.Coefficients.Estimate;
Comp = table(mdl.CoefficientNames', b, mdl.Coefficients.SE, SE_white, SE_hac, ...
             b./SE_hac, VariableNames=["المعامل","التقدير","SE_OLS","SE_White","SE_HAC","t_HAC"]);
disp(Comp);

% 6. المعالجة (المسار ب: دالة hac الجاهزة في Econometrics Toolbox)
% [~, SE_white_tb] = hac(mdl, Type="HC",  Weights="HC1", Display="off");
% [~, SE_hac_tb]   = hac(mdl, Type="HAC", Bandwidth=4,   Display="off");
