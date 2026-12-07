function bank = make_rb_bank(N, M, seed, H)
% MAKE_RB_BANK  Fixed random numbers (and optionally X1 = L1*Z) for rough Bergomi.
%   Inputs : N    time steps per maturity (50 calibration, 100 final)
%            M    total paths (M/2 antithetic pairs)
%            seed integer seed (2026 for calibration, other for tests/final)
%            H    (optional) Hurst index; if given, X1 = rb_cov(H,N)*Z is built
%   Output : bank struct with fields Z, Zperp, N, M, seed, [H, X1]
%   Example: bank = make_rb_bank(50, 20000, 2026, 0.1);
    rng(seed);
    bank.N = N;  bank.M = M;  bank.seed = seed;
    bank.Z     = randn(2*N, M/2);
    bank.Zperp = randn(N,   M/2);
    if nargin >= 4 && ~isempty(H)
        bank.H  = H;
        L1      = rb_cov(H, N);          % cached by H inside rb_cov
        bank.X1 = L1 * bank.Z;           % 2N x M/2
    end
end