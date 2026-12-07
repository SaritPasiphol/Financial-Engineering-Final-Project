% rerun everything

root = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(root));
rng(2026);
t_start = tic;

% data
% config = make_cfg();
% csv_file = fullfile(root, 'data', 'spx_20261204.csv');
% market = load_market(csv_file, config);
% S.mkt = market;
% save(fullfile(root, 'data', 'market.mat'), '-struct', 'S');

% checks
chk_files = dir(fullfile(root, 'checks', 'check*.m'));
for i_chk = 1:numel(chk_files)
    fprintf('--- %s\n', chk_files(i_chk).name);
    chk = chk_files(i_chk);
    run_isolated(fullfile(chk.folder, chk.name));
end

% calibration and analysis
run_isolated(fullfile(root, 'run', 'run_calibration.m'));
run_isolated(fullfile(root, 'run', 'run_analysis.m'));
fprintf('\nAll done in %.1f min.\n', toc(t_start)/60);

function run_isolated(script_file)
% run script in its own workspace
run(script_file);
fprintf('\n');
end
