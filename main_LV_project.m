%% MAIN_LV_PROJECT  Patient-Specific Left Ventricular Mechanics and Cardiac
%  Function Modeling - computational study (representative/synthetic data)
%
%  Run this script from the project folder:   >> main_LV_project
%
%  Pipeline
%   1  configuration                    (config/lv_config.m)
%   2  simulate 4 scenarios             (time-varying elastance + EDPVR +
%                                         valves + 3-element Windkessel)
%   3  cardiac-function metrics         (EDV, ESV, SV, EF, CO, SW, Ees, Ea,
%                                         Ea/Ees)
%   4  Ees estimator comparison         (single point vs preload sweep)
%   5  local + global sensitivity, Monte Carlo uncertainty
%   6  response surfaces                (stiffness x contractility,
%                                         resistance x compliance)
%   7  spatially distributed 17-segment model (NOT finite elements)
%   8  plausibility screen + numerical verification suite
%   9  export tables, figures, animation
%
%  Requirements: base MATLAB R2020a or newer (tiledlayout, exportgraphics).
%  No toolboxes are used. Expected run time: a few minutes.
%
%  All parameters are REPRESENTATIVE / SYNTHETIC. Nothing produced here is a
%  patient-specific finding; see README.md for the incorporation of cardiac
%  MRI data.

clear; close all; clc;
projectRoot = fileparts(mfilename('fullpath'));
addpath(fullfile(projectRoot, 'config'));
addpath(fullfile(projectRoot, 'functions'));
tStart = tic;

%% 1. Configuration --------------------------------------------------------
cfg = lv_config();
K = numel(cfg.scenarios);
if ~exist(cfg.paths.figures, 'dir'), mkdir(cfg.paths.figures); end
if ~exist(cfg.paths.results, 'dir'), mkdir(cfg.paths.results); end
fprintf('LV mechanics project: %d scenarios, HR = %d bpm\n', K, cfg.sim.HR);

%% 2-3. Simulate scenarios and compute metrics -----------------------------
R = struct();
R.par = cell(1, K); R.sim = cell(1, K); R.metrics = cell(1, K);
for k = 1:K
    R.par{k}     = scenario_params(cfg, k);
    R.sim{k}     = simulate_lv(R.par{k}, cfg);
    R.metrics{k} = compute_metrics(R.sim{k});
    fprintf('  %-34s EDV %5.1f  ESV %5.1f  SV %5.1f  EF %4.1f %%  MAP %5.1f\n', ...
        cfg.scenarios(k).label, R.metrics{k}.EDV, R.metrics{k}.ESV, ...
        R.metrics{k}.SV, R.metrics{k}.EF, R.metrics{k}.MAP);
end
allM = struct();
for fn = fieldnames(R.metrics{1})'
    allM.(fn{1}) = cellfun(@(m) m.(fn{1}), R.metrics);
end
R.metricsTable = metrics_table(allM, {cfg.scenarios.name});
disp(R.metricsTable(:, {'EDV','ESV','SV','EF','CO','SW_J','Ea','Ees_ES','Coupling'}));

%% 4. Ees estimators -------------------------------------------------------
R.ees = cell(1, K);
for k = 1:K
    R.ees{k} = estimate_ees_preload_sweep(R.par{k}, cfg);
end

%% 5. Sensitivity and uncertainty ------------------------------------------
R.oat = cell(1, K); R.prcc = cell(1, K); R.uq = cell(1, K);
for k = 1:K
    rng(cfg.seed + k, 'twister');               % reproducible sampling
    R.oat{k}  = sensitivity_oat(R.par{k}, cfg);
    R.prcc{k} = sensitivity_global_prcc(R.par{k}, cfg);
    R.uq{k}   = uq_monte_carlo(R.par{k}, cfg);
    fprintf('  sensitivity/UQ done: %s (UQ converged %.1f %%)\n', ...
        cfg.scenarios(k).name, 100 * R.uq{k}.fracConverged);
end

%% 6. Response surfaces (healthy baseline) ---------------------------------
R.surf = response_surfaces(R.par{1}, cfg);

%% 7. Spatially distributed regional model (synthetic deficit) -------------
R.regional = regional_model(R.par{1}, cfg, cfg.scenarios(1).mass_g);
fprintf('  regional model: EF %.1f %% (uniform) -> %.1f %% (regional deficit)\n', ...
    R.regional.m0.EF, R.regional.mH.EF);

%% 8. Plausibility screen and verification ---------------------------------
R.val = validate_against_reference(R.metrics, cfg);
disp(R.val.healthyTable);
disp(R.val.directionTable);
R.verification = run_verification(cfg, R);
disp(R.verification);
if ~all(R.verification.Passed)
    warning('main:verification', 'Some verification tests failed - inspect table12.');
end

%% 9. Export ----------------------------------------------------------------
write_results(R, cfg);
make_figures(R, cfg);
if cfg.plot.makeAnimation
    try
        animate_cardiac_cycle(R, cfg);
    catch ME
        warning('main:animation', 'Animation skipped: %s', ME.message);
    end
end
fprintf('Done in %.1f s. Figures: %s\nResults: %s\n', toc(tStart), ...
    cfg.paths.figures, cfg.paths.results);
