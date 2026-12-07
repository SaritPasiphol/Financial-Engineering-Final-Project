function bank = make_rb_bank(N, M, seed, H)
% random numbers for rough bergomi

% normals
rng(seed);
bank.N = N;
bank.M = M;
bank.seed = seed;
bank.Z = randn(2*N, M/2);
bank.Zperp = randn(N, M/2);

% X1 = L1*Z if H given
if nargin >= 4 && ~isempty(H)
    bank.H = H;
    L1 = rb_cov(H, N);
    bank.X1 = L1*bank.Z;
end
end
