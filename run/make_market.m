clear;
clc;
root = fileparts(fileparts(mfilename('fullpath')));
cd(root);
addpath(genpath(root))

cfg.valDate = datetime(2026,12,4);
cfg.targetDays = [7 14 27 42 77 105 133];
cfg.minDays = 3;

cfg.dtb3 = 0.0422;
cfg.nFwd = 20;

cfg.maxRelSpread = 0.3;
cfg.zMin = -2.5;  cfg.zMax = 1.5;
cfg.KS0Min = 0.8; cfg.KS0Max = 1.1;
cfg.nThin = 15;
cfg.tSplit = 30/365;

mkt = load_market(fullfile('data','spx_20261204.csv'),cfg);
save(fullfile('data','market.mat'), 'mkt');
fprintf('Saved data/market.mat\n');