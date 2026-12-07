% build data/market.mat from raw csv

clear;
clc;
root = fileparts(fileparts(mfilename('fullpath')));
cd(root);
addpath(genpath(root));

% dates
config.valDate = datetime(2026, 12, 4);
config.targetDays = [7 14 27 42 77 105 133];
config.minDays = 3;

% rate and forward
config.dtb3 = 0.0422;
config.nFwd = 20;

% cleaning
config.maxRelSpread = 0.3;
config.zMin = -2.5;
config.zMax = 1.5;
config.KS0Min = 0.8;
config.KS0Max = 1.1;
config.nThin = 15;
config.tSplit = 30/365;

% build and save
market = load_market(fullfile('data', 'spx_20261204.csv'), config);
S.mkt = market;
save(fullfile('data', 'market.mat'), '-struct', 'S');
fprintf('Saved data/market.mat\n');
