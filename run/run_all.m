% RUN_ALL  Regenerate every number and figure. Usage: run('run/run_all.m')
root = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(root));  rng(2026);
tStart = tic;

% 1. Data (A): rebuild market.mat from the frozen raw CSV
% cfg = make_cfg();
% mkt = load_market(fullfile(root,'data','spx_20261204.csv'), cfg);
% save(fullfile(root,'data','market.mat'), 'mkt');

% 2. Checks (B, C, D): each script prints one PASS/FAIL line
chk = dir(fullfile(root,'checks','check*.m'));
for i = 1:numel(chk)
    fprintf('--- %s\n', chk(i).name);
    run(fullfile(chk(i).folder, chk(i).name));
end

% 3. Calibration and analysis
run(fullfile(root,'run','run_calibration.m'));
run(fullfile(root,'run','run_analysis.m'));
fprintf('\nAll done in %.1f min.\n', toc(tStart)/60);