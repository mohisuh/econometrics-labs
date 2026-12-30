%% ========================================================================
% كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (MATLAB R2026b)
% الفصل الثاني عشر: التدريب والاختبار، Lasso وRidge، والانحدار اللوجستي (Logit)
%% ========================================================================
clear; clc; close all;
rng(2026);

T = readtable("data_ch12_targeting.xlsx");
featNames = ["INC","HHSIZE","EMP","RENT","ASSETS"];

% 1. تقسيم البيانات: 70% تدريب و 30% اختبار
cv   = cvpartition(height(T), "HoldOut", 0.30);
T_tr = T(training(cv), :);
T_te = T(test(cv), :);

X_tr = T_tr{:, featNames};  y_tr = T_tr.GAP;
X_te = T_te{:, featNames};  y_te = T_te.GAP;

% 2. مقارنة OLS و Lasso و Ridge على عينة الاختبار (خارج العينة)
% (أ) OLS الاعتيادي
mdl_ols = fitlm(T_tr, "GAP ~ INC + HHSIZE + EMP + RENT + ASSETS");
mse_ols = mean((y_te - predict(mdl_ols, T_te)).^2);

% (ب) Lasso مع التحقق المتقاطع (5-Fold CV)
[B_las, FitInfo] = lasso(X_tr, y_tr, "CV", 5, "PredictorNames", featNames);
idxMin = FitInfo.IndexMinMSE;
b_las  = B_las(:, idxMin);
b0_las = FitInfo.Intercept(idxMin);
y_hat_las = b0_las + X_te * b_las;
mse_las   = mean((y_te - y_hat_las).^2);

% (ج) Ridge (المعامل الأخير 0 يعيد القاطع والمعاملات بالمقياس الأصلي مباشرةً!)
b_rid = ridge(y_tr, X_tr, FitInfo.LambdaMinMSE * height(T_tr), 0);
y_hat_rid = [ones(height(T_te),1), X_te] * b_rid;
mse_rid   = mean((y_te - y_hat_rid).^2);

fprintf("=== مقارنة خطأ التنبؤ خارج العينة (Test MSE) ===\n");
fprintf("OLS = %.4f | Ridge = %.4f | Lasso = %.4f (معاملات نشطة = %d/%d)\n\n", ...
        mse_ols, mse_rid, mse_las, sum(abs(b_las) > 1e-6), numel(b_las));

% رسم مسار التحقق المتقاطع لـ Lasso
lassoPlot(B_las, FitInfo, "PlotType", "CV");
title("اختيار معامل العقوبة λ في Lasso عبر التحقق المتقاطع");

% 3. نموذج الاختيار الثنائي (Binary Logit) للاستهداف الذكي للأسر المستحقة
mdl_logit = fitglm(T_tr, "NEED ~ INC + HHSIZE + EMP + RENT", ...
                   "Distribution", "binomial", "Link", "logit");
disp(mdl_logit);

% التنبؤ بالاحتمالات على عينة الاختبار وبناء مصفوفة التصنيف
prob_te = predict(mdl_logit, T_te);
pred_te = double(prob_te >= 0.50);
C_mat   = confusionmat(T_te.NEED, pred_te);
acc_pct = 100 * sum(diag(C_mat)) / sum(C_mat(:));
fprintf("دقة التصنيف خارج العينة لنموذج Logit = %.2f%%\n", acc_pct);
disp("مصفوفة التصنيف (الصفوف: فعلي [0,1] | الأعمدة: متنبأ [0,1]):");
disp(C_mat);
