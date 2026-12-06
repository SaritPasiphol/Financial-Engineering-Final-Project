function mkt = load_market(csvFile, cfg)
% LOAD_MARKET  Build the market struct from a Cboe SPX quote CSV.
%   csvFile : path to the raw Cboe CSV
%   cfg     : settings struct (valDate, targetDays, filters)
%   mkt     : market struct (see coding plan, Section 4)
% Example: mkt = load_market('data/spx_20261204.csv', cfg);

% --- 1. Read spot from line 1 ---
% (your code)
fid = fopen(csvFile);
line1 = fgetl(fid);
fclose(fid);
tok = regexp(line1, 'Last:\s*([\d.]+)','tokens');
S0 = str2double(tok{1}{1});
% --- 2. Read the option table ---
% (your code)
names = {'Expiry','CallSym','CLast','CNet','CBid','CAsk','CVol','CIV','CDelta','CGamma','COI', ...
    'Strike','PutSym','PLast','PNet','PBid','PAsk','PVol','PIV','PDelta','PGamma','POI'};
opts  = delimitedTextImportOptions('NumVariables', 22, 'VariableNames', names, ...
    'DataLines', [4 Inf], 'Delimiter', ',');
opts  = setvartype(opts, names, 'double');
opts  = setvartype(opts, {'Expiry','CallSym','PutSym'}, 'string');
raw   = readtable(csvFile, opts);
raw.ExpDate = datetime(raw.Expiry, 'InputFormat', 'eee MMM dd yyyy', 'Locale', 'en_US');
fprintf('Read %d rows, S0 = %.2f\n', height(raw), S0);

%% 3. Keep SPXW (PM-settled) only
raw = raw(startsWith(raw.CallSym, "SPXW"), :);


%% 4. Pick the expiry closest to each target number of days
expAll = unique(raw.ExpDate);
dteAll = days(expAll - cfg.valDate);
ok     = dteAll >= cfg.minDays;
expAll = expAll(ok);  dteAll = dteAll(ok);
expiries = NaT(numel(cfg.targetDays), 1);
for i = 1:numel(cfg.targetDays)
    [~, ix] = min(abs(dteAll - cfg.targetDays(i)));
    expiries(i) = expAll(ix);
end
expiries = unique(expiries);                 % sorted, no duplicates
raw = raw(ismember(raw.ExpDate, expiries), :);
raw.T = days(raw.ExpDate - cfg.valDate) / 365;

for i = 1:numel(expiries)
    fprintf('%s  %3d days  T = %.4f  rows = %d\n', datestr(expiries(i)), ...
        days(expiries(i) - cfg.valDate), days(expiries(i) - cfg.valDate)/365, ...
        sum(raw.ExpDate == expiries(i)));
end


%% 5. Discount factor (T-bill) and forward (put-call parity) per expiry
r   = -365/91 * log(1 - cfg.dtb3*91/360);   % T-bill discount quote -> continuous rate
nE  = numel(expiries);
Te  = days(expiries - cfg.valDate) / 365;   % T of each expiry
D   = exp(-r * Te);
F   = zeros(nE,1);  rPar = zeros(nE,1);
raw.CMid = (raw.CBid + raw.CAsk) / 2;
raw.PMid = (raw.PBid + raw.PAsk) / 2;

fprintf('\nT-bill continuous rate r = %.4f\n', r);
fprintf('Expiry          T       D        F         F/S0-1   r_parity\n');
for j = 1:nE
    s = raw(raw.ExpDate == expiries(j) & raw.CBid > 0 & raw.PBid > 0, :);  % both sides quoted
    [~, ord] = sort(abs(s.Strike - S0));
    s = s(ord(1:min(cfg.nFwd, height(s))), :);       % strikes nearest S0
    y = s.CMid - s.PMid;                              % C - P
    F(j) = median(s.Strike + y / D(j));               % parity forward
    p = polyfit(s.Strike, y, 1);                      % C-P = p(1)*K + p(2), p(1) = -D
    rPar(j) = -log(-p(1)) / Te(j);                    % sanity check only
    fprintf('%s  %.4f  %.5f  %8.2f  %+.4f   %.4f\n', datestr(expiries(j)), ...
        Te(j), D(j), F(j), F(j)/S0 - 1, rPar(j));
end


%% 6. One row per option: stack calls on top of puts
n   = height(raw);
opt = table();
opt.ExpDate = [raw.ExpDate; raw.ExpDate];
opt.T       = [raw.T;       raw.T];
opt.K       = [raw.Strike;  raw.Strike];
opt.isCall  = [true(n,1);   false(n,1)];
opt.bid     = [raw.CBid;    raw.PBid];
opt.ask     = [raw.CAsk;    raw.PAsk];
opt.mid     = (opt.bid + opt.ask) / 2;
[~, opt.j]  = ismember(opt.ExpDate, expiries);   % which expiry (1..nE)
opt.F = F(opt.j);   opt.D = D(opt.j);
cnt.start = height(opt);


%% 7. Cleaning
% Rule 1: two-sided quote with a reasonable spread
keep = opt.bid > 0 & (opt.ask - opt.bid) ./ opt.mid <= cfg.maxRelSpread;
opt  = opt(keep,:);  cnt.quote = height(opt);


% Rule 2: out-of-the-money only
keep = (opt.isCall & opt.K >= opt.F) | (~opt.isCall & opt.K < opt.F);
opt  = opt(keep,:);  cnt.otm = height(opt);


% Rule 3: strike range scaled by maturity
opt.k   = log(opt.K ./ opt.F);
sigATM0 = zeros(nE,1);
keep    = false(height(opt),1);
for j = 1:nE
    in = find(opt.j == j);
    [~, i] = min(abs(opt.K(in) - F(j)));                         % option nearest the forward
    sigATM0(j) = sqrt(2*pi/Te(j)) * opt.mid(in(i)) / (D(j)*F(j)); % first-pass ATM vol
    z = opt.k(in) / (sigATM0(j) * sqrt(Te(j)));
    keep(in) = z >= cfg.zMin & z <= cfg.zMax & ...
        opt.K(in)/S0 >= cfg.KS0Min & opt.K(in)/S0 <= cfg.KS0Max;
end
opt = opt(keep,:);  cnt.range = height(opt);


% Rule 4: thin to about nThin strikes per expiry, evenly spaced in k
opt  = sortrows(opt, {'j','K'});
keep = false(height(opt),1);
for j = 1:nE
    in   = find(opt.j == j);
    grid = linspace(min(opt.k(in)), max(opt.k(in)), cfg.nThin);
    for g = grid
        [~, i] = min(abs(opt.k(in) - g));
        keep(in(i)) = true;
    end
end
opt = opt(keep,:);  cnt.thin = height(opt);

fprintf('\nCleaning: start %d -> quote %d -> OTM %d -> range %d -> thin %d\n', ...
    cnt.start, cnt.quote, cnt.otm, cnt.range, cnt.thin);
for j = 1:nE
    in = opt.j == j;
    fprintf('%s  sigATM0 = %.4f  n = %2d  K = %g to %g\n', datestr(expiries(j)), ...
        sigATM0(j), sum(in), min(opt.K(in)), max(opt.K(in)));
end


%% 8. Market implied vol for every option
opt.iv = NaN(height(opt),1);
for m = 1:height(opt)
    opt.iv(m) = iv_black(opt.mid(m), opt.F(m), opt.D(m), opt.T(m), opt.K(m), opt.isCall(m));
end
cnt.ivNaN = sum(isnan(opt.iv));
opt = opt(~isnan(opt.iv),:);  cnt.final = height(opt);
fprintf('\nIV: %d failed, %d options left\n', cnt.ivNaN, cnt.final);
for j = 1:nE
    in = opt.j == j;
    fprintf('%s  IV from %.4f to %.4f\n', datestr(expiries(j)), min(opt.iv(in)), max(opt.iv(in)));
end


%% 9. ATM vol per expiry and shared initial variance xi0 (30-day rule)
sigATM = zeros(nE,1);
for j = 1:nE
    in = opt.j == j;
    sigATM(j) = interp1(opt.k(in), opt.iv(in), 0, 'linear');  % IV at k = 0
end
w   = sigATM.^2 .* Te;                                % total implied variance
t30 = 30/365;
xi0 = interp1(Te, w, t30, 'linear') / t30;
fprintf('\nATM vols: %s\n', sprintf('%.4f ', sigATM));
fprintf('xi0 = %.5f  (= vol %.4f)\n', xi0, sqrt(xi0));


%% Output: market struct (fields agreed in the coding plan)
mkt = struct();
mkt.S0          = S0;
mkt.valDate     = cfg.valDate;
mkt.expiryDates = expiries;          % datetimes, for labels
mkt.expiries    = Te;                % maturities T_j in years (plan's field)
mkt.r = r;   mkt.D = D;   mkt.F = F; % one per expiry
mkt.T      = opt.T;                  % one entry per option from here
mkt.K      = opt.K;
mkt.isCall = opt.isCall;
mkt.j      = opt.j;
mkt.k      = opt.k;
mkt.mid    = opt.mid;
mkt.ivMkt  = opt.iv;
mkt.isCal  = opt.T >= cfg.tSplit;
mkt.sigATM = sigATM;
mkt.xi0    = xi0;
mkt.cnt    = cnt;                    % cleaning counts, for the report
mkt.cfg    = cfg;                    % settings used, for reproducibility
fprintf('Calibration options: %d, test options: %d\n', sum(mkt.isCal), sum(~mkt.isCal));
end


function P = black_price(sig, F, D, T, K, isCall)
% Black (forward) formula for one option
Ncdf = @(x) 0.5 * erfc(-x / sqrt(2));          % standard normal CDF, no toolbox needed
d1 = (log(F/K) + 0.5*sig^2*T) / (sig*sqrt(T));
d2 = d1 - sig*sqrt(T);
if isCall
    P = D * (F*Ncdf(d1) - K*Ncdf(d2));
else
    P = D * (K*Ncdf(-d2) - F*Ncdf(-d1));
end
end


function iv = iv_black(P, F, D, T, K, isCall)
% Implied vol: the sigma in [0.0001, 5] that matches price P; NaN if none
f = @(s) black_price(s, F, D, T, K, isCall) - P;
if f(1e-4) * f(5) > 0
    iv = NaN;                       % no sign change, so no solution in the range
else
    iv = fzero(f, [1e-4, 5]);
end
end