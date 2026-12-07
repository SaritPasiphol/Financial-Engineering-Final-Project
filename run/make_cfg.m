function cfg = make_cfg()
% MAKE_CFG  Settings for load_market.
%   Example: cfg = make_cfg();  mkt = load_market('data/spx_20261204.csv', cfg);
    cfg.valDate      = datetime(2026,12,4);      % Friday close
    cfg.minDays      = 3;                        % skip expiries within 3 days (plan 2.4)
    cfg.targetDays   = [7 14 27 42 77 105 133];  % picks the nearest available SPXW expiry
    cfg.dtb3         = 0.0430;
    cfg.nFwd         = 10;                       % strikes nearest S0 for parity forward
    cfg.maxRelSpread = 0.3;                      % rule 1
    cfg.zMin         = -2.5;  cfg.zMax = 1.5;    % rule 3, standardized moneyness
    cfg.KS0Min       = 0.8;   cfg.KS0Max = 1.1;  % rule 3, K/S0 band
    cfg.nThin        = 15;                       % rule 4
    cfg.tSplit       = 30/365;                   % isCal = T >= tSplit
end