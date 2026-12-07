function market = load_market(csv_file, config)
% build market struct from cboe spx csv

% spot price
fid = fopen(csv_file);
line1 = fgetl(fid);
fclose(fid);
tok = regexp(line1, 'Last:\s*([\d.]+)', 'tokens');
S0 = str2double(tok{1}{1});

% read option table
names = {'Expiry', 'CallSym', 'CLast', 'CNet', 'CBid', 'CAsk', ...
    'CVol', 'CIV', 'CDelta', 'CGamma', 'COI', ...
    'Strike', 'PutSym', 'PLast', 'PNet', 'PBid', 'PAsk', ...
    'PVol', 'PIV', 'PDelta', 'PGamma', 'POI'};
opts = delimitedTextImportOptions('NumVariables', 22, ...
    'VariableNames', names, 'DataLines', [4 Inf], 'Delimiter', ',');
opts = setvartype(opts, names, 'double');
opts = setvartype(opts, {'Expiry', 'CallSym', 'PutSym'}, 'string');
raw = readtable(csv_file, opts);
raw.ExpDate = datetime(raw.Expiry, ...
    'InputFormat', 'eee MMM dd yyyy', 'Locale', 'en_US');
fprintf('Read %d rows, S0 = %.2f\n', height(raw), S0);

% keep SPXW only
raw = raw(startsWith(raw.CallSym, "SPXW"), :);

% pick expiries
exp_all = unique(raw.ExpDate);
days_all = days(exp_all-config.valDate);
ok = days_all >= config.minDays;
exp_all = exp_all(ok);
days_all = days_all(ok);
expiries = NaT(numel(config.targetDays), 1);
for i = 1:numel(config.targetDays)
    [~, ix] = min(abs(days_all-config.targetDays(i)));
    expiries(i) = exp_all(ix);
end
expiries = unique(expiries);
raw = raw(ismember(raw.ExpDate, expiries), :);
raw.T = days(raw.ExpDate-config.valDate)/365;

for i = 1:numel(expiries)
    n_days = days(expiries(i)-config.valDate);
    fprintf('%s  %3d days  T = %.4f  rows = %d\n', ...
        datestr(expiries(i)), n_days, n_days/365, ...
        sum(raw.ExpDate == expiries(i)));
end

% discount factor
r = -365/91*log(1-config.dtb3*91/360);
n_exp = numel(expiries);
Te = days(expiries-config.valDate)/365;
D = exp(-r*Te);
F = zeros(n_exp, 1);
r_parity = zeros(n_exp, 1);
raw.CMid = (raw.CBid+raw.CAsk)/2;
raw.PMid = (raw.PBid+raw.PAsk)/2;

% forward by parity
fprintf('\nT-bill continuous rate r = %.4f\n', r);
fprintf('Expiry          T       D        F         F/S0-1   r_parity\n');
for j = 1:n_exp
    s = raw(raw.ExpDate == expiries(j) & raw.CBid > 0 & raw.PBid > 0, :);
    [~, ord] = sort(abs(s.Strike-S0));
    s = s(ord(1:min(config.nFwd, height(s))), :);
    y = s.CMid-s.PMid;
    F(j) = median(s.Strike+y/D(j));
    p = polyfit(s.Strike, y, 1);
    r_parity(j) = -log(-p(1))/Te(j);
    fprintf('%s  %.4f  %.5f  %8.2f  %+.4f   %.4f\n', ...
        datestr(expiries(j)), ...
        Te(j), D(j), F(j), F(j)/S0-1, r_parity(j));
end

% one row per option
n = height(raw);
options = table();
options.ExpDate = [raw.ExpDate; raw.ExpDate];
options.T = [raw.T; raw.T];
options.K = [raw.Strike; raw.Strike];
options.isCall = [true(n, 1); false(n, 1)];
options.bid = [raw.CBid; raw.PBid];
options.ask = [raw.CAsk; raw.PAsk];
options.mid = (options.bid+options.ask)/2;
[~, options.j] = ismember(options.ExpDate, expiries);
options.F = F(options.j);
options.D = D(options.j);
counts.start = height(options);

% cleaning
% rule 1: spread
spread = (options.ask-options.bid)./options.mid;
keep = options.bid > 0 & spread <= config.maxRelSpread;
options = options(keep, :);
counts.quote = height(options);

% rule 2: OTM only
keep = (options.isCall & options.K >= options.F) | ...
    (~options.isCall & options.K < options.F);
options = options(keep, :);
counts.otm = height(options);

% rule 3: strike range
options.k = log(options.K./options.F);
sigma_atm0 = zeros(n_exp, 1);
keep = false(height(options), 1);
for j = 1:n_exp
    in = find(options.j == j);
    [~, i] = min(abs(options.K(in)-F(j)));
    sigma_atm0(j) = sqrt(2*pi/Te(j))*options.mid(in(i))/(D(j)*F(j));
    z = options.k(in)/(sigma_atm0(j)*sqrt(Te(j)));
    KS0 = options.K(in)/S0;
    keep(in) = z >= config.zMin & z <= config.zMax ...
        & KS0 >= config.KS0Min & KS0 <= config.KS0Max;
end
options = options(keep, :);
counts.range = height(options);

% rule 4: thin to nThin strikes
options = sortrows(options, {'j', 'K'});
keep = false(height(options), 1);
for j = 1:n_exp
    in = find(options.j == j);
    grid = linspace(min(options.k(in)), max(options.k(in)), config.nThin);
    for g = grid
        [~, i] = min(abs(options.k(in)-g));
        keep(in(i)) = true;
    end
end
options = options(keep, :);
counts.thin = height(options);

% report
fprintf(['\nCleaning: start %d -> quote %d -> OTM %d ' ...
         '-> range %d -> thin %d\n'], counts.start, ...
    counts.quote, counts.otm, counts.range, counts.thin);
for j = 1:n_exp
    in = options.j == j;
    fprintf('%s  sigATM0 = %.4f  n = %2d  K = %g to %g\n', ...
        datestr(expiries(j)), sigma_atm0(j), sum(in), ...
        min(options.K(in)), max(options.K(in)));
end

% market iv per expiry
options.iv = nan(height(options), 1);
for j = 1:n_exp
    in = options.j == j;
    options.iv(in) = implied_vol(options.mid(in), F(j), D(j), Te(j), ...
        options.K(in), options.isCall(in));
end
counts.ivNaN = sum(isnan(options.iv));
options = options(~isnan(options.iv), :);
counts.final = height(options);
fprintf('\nIV: %d failed, %d options left\n', counts.ivNaN, counts.final);
for j = 1:n_exp
    in = options.j == j;
    fprintf('%s  IV from %.4f to %.4f\n', datestr(expiries(j)), ...
        min(options.iv(in)), max(options.iv(in)));
end

% ATM vol and xi0
sigma_atm = zeros(n_exp, 1);
for j = 1:n_exp
    in = options.j == j;
    sigma_atm(j) = interp1(options.k(in), options.iv(in), 0);
end
w = sigma_atm.^2.*Te;
t30 = 30/365;
xi0 = interp1(Te, w, t30, 'linear')/t30;
fprintf('\nATM vols: %s\n', sprintf('%.4f ', sigma_atm));
fprintf('xi0 = %.5f  (= vol %.4f)\n', xi0, sqrt(xi0));

% output
% per expiry
market = struct();
market.S0 = S0;
market.valDate = config.valDate;
market.expiryDates = expiries;
market.expiries = Te;
market.r = r;
market.D = D;
market.F = F;

% per option
market.T = options.T;
market.K = options.K;
market.isCall = options.isCall;
market.j = options.j;
market.k = options.k;
market.mid = options.mid;
market.ivMkt = options.iv;
market.isCal = options.T >= config.tSplit;

% summary
market.sigATM = sigma_atm;
market.xi0 = xi0;
market.cnt = counts;
market.cfg = config;
fprintf('Calibration options: %d, test options: %d\n', ...
    sum(market.isCal), sum(~market.isCal));
end
