function config = make_cfg()
% settings for load_market

% dates
config.valDate = datetime(2026, 12, 4);
config.minDays = 3;
config.targetDays = [7 14 27 42 77 105 133];

% rate and forward
config.dtb3 = 0.0430;
config.nFwd = 10;

% cleaning
config.maxRelSpread = 0.3;
config.zMin = -2.5;
config.zMax = 1.5;
config.KS0Min = 0.8;
config.KS0Max = 1.1;
config.nThin = 15;

% calibration split
config.tSplit = 30/365;
end
