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

% keep SPXW only
raw = raw(startsWith(raw.CallSym, "SPXW"), :);

% pick expiries nearest target days
exp_all = unique(raw.ExpDate);
exp_all = exp_all(days(exp_all-config.valDate) >= config.minDays);
days_all = days(exp_all-config.valDate);
expiries = NaT(numel(config.targetDays), 1);
for i = 1:numel(config.targetDays)
    [~, ix] = min(abs(days_all-config.targetDays(i)));
    expiries(i) = exp_all(ix);
end
expiries = unique(expiries);
raw = raw(ismember(raw.ExpDate, expiries), :);
[~, raw.j] = ismember(raw.ExpDate, expiries);

% discount factor
r = -365/91*log(1-config.dtb3*91/360);
n_exp = numel(expiries);
Te = days(expiries-config.valDate)/365;
D = exp(-r*Te);

% forward by parity, median over nFwd strikes near S0
F = zeros(n_exp, 1);
for j = 1:n_exp
    s = raw(raw.j == j & raw.CBid > 0 & raw.PBid > 0, :);
    [~, ord] = sort(abs(s.Strike-S0));
    s = s(ord(1:min(config.nFwd, height(s))), :);
    y = (s.CBid+s.CAsk)/2-(s.PBid+s.PAsk)/2;
    F(j) = median(s.Strike+y/D(j));
end

% one row per option
n = height(raw);
options = table();
options.j = [raw.j; raw.j];
options.T = Te(options.j);
options.K = [raw.Strike; raw.Strike];
options.isCall = [true(n, 1); false(n, 1)];
options.bid = [raw.CBid; raw.PBid];
options.ask = [raw.CAsk; raw.PAsk];
options.mid = (options.bid+options.ask)/2;
options.F = F(options.j);
counts.start = height(options);

% spread
spread = (options.ask-options.bid)./options.mid;
options = options(options.bid > 0 & spread <= config.maxRelSpread, :);
counts.quote = height(options);

% OTM only
keep = (options.isCall & options.K >= options.F) | ...
    (~options.isCall & options.K < options.F);
options = options(keep, :);
counts.otm = height(options);

% strike range
options.k = log(options.K./options.F);
keep = false(height(options), 1);
for j = 1:n_exp
    in = find(options.j == j);
    [~, i] = min(abs(options.K(in)-F(j)));
    sigma_atm0 = sqrt(2*pi/Te(j))*options.mid(in(i))/(D(j)*F(j));
    z = options.k(in)/(sigma_atm0*sqrt(Te(j)));
    KS0 = options.K(in)/S0;
    keep(in) = z >= config.zMin & z <= config.zMax ...
        & KS0 >= config.KS0Min & KS0 <= config.KS0Max;
end
options = options(keep, :);
counts.range = height(options);

% thin to nThin strikes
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

% market iv per expiry
options.iv = nan(height(options), 1);
for j = 1:n_exp
    in = options.j == j;
    options.iv(in) = implied_vol(options.mid(in), F(j), D(j), Te(j), ...
        options.K(in), options.isCall(in));
end
options = options(~isnan(options.iv), :);
counts.final = height(options);

% ATM vol and xi0 from 30-day total variance
sigma_atm = zeros(n_exp, 1);
for j = 1:n_exp
    in = options.j == j;
    sigma_atm(j) = interp1(options.k(in), options.iv(in), 0);
end
t30 = 30/365;
xi0 = interp1(Te, sigma_atm.^2.*Te, t30)/t30;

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
end
