% RUN_ALL  Regenerate every number and figure. Usage: run('run/run_all.m')
root = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(root));  rng(2026);
tStart = tic;

% 1. Data (A): rebuild market.mat from the frozen raw CSV
% cfg = make_cfg();
% mkt = load_market(fullfile(root,'data','spx_20261204.csv'), cfg);
% save(fullfile(root,'data','market.mat'), 'mkt');

% 2. Checks (B, C, D): each script prints one PASS/FAIL line
% Each script runs in its own workspace (run_isolated), so a check that reuses
% a name such as chk, i, root or tStart cannot overwrite run_all's variables.
chkFiles = dir(fullfile(root,'checks','check*.m'));
for iChk = 1:numel(chkFiles)
    fprintf('--- %s\n', chkFiles(iChk).name);
    run_isolated(fullfile(chkFiles(iChk).folder, chkFiles(iChk).name));
end

% 3. Calibration and analysis (each loads what it needs from disk)
run_isolated(fullfile(root,'run','run_calibration.m'));
run_isolated(fullfile(root,'run','run_analysis.m'));
fprintf('\nAll done in %.1f min.\n', toc(tStart)/60);

function run_isolated(scriptFile)
% RUN_ISOLATED  Run a script inside this function's private workspace.
    run(scriptFile);
    fprintf('\n');
end