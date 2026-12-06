function [P, se] = heston_mc(Theta, F, D, T, K, isCall, M, N)
% estimates european call/put prices using the heston model with antithetic
% sampling technique
% INPUTS
% Theta = [v0 kappa theta delta rho]. Scalar
% F = forward price. Scalar
% D = discount factor. Scalar
% T = time to maturity. Scalar
% K = strike prices. Col vec
% isCall = true for call, false for put. same size as K
% M = n. simulation
% N = n. time steps
% OUTPUTS
% P = option prices. Col vec
% se = std of P. Col vec

v0 = Theta(1);
kappa = Theta(2);
theta = Theta(3);
delta = Theta(4);
rho = Theta(5);

K = K(:);
isCall = logical(isCall(:));
if isscalar(isCall)
    isCall = repmat(isCall, size(K));
end

dt = T/N;
M2 = round(M/2);

logS1 = log(F) * ones(M2, 1);
logS2 = log(F) * ones(M2, 1);
v1 = v0*ones(M2, 1);
v2 = v0*ones(M2, 1);

for j = 1:N
    eps_vec = mvnrnd([0 0], [1 rho; rho 1], M2);
    vplus1 = max(v1, 0);
    vplus2 = max(v2, 0);

    logS1 = logS1 - 0.5*vplus1*dt + sqrt(vplus1*dt).*eps_vec(:, 1);
    v1 = v1 + kappa * (theta - vplus1)*dt + delta * sqrt(vplus1 * dt) .* eps_vec(:, 2);

    logS2 = logS2 - 0.5*vplus2*dt - sqrt(vplus2*dt).*eps_vec(:, 1);
    v2 = v2 + kappa * (theta - vplus2)*dt - delta * sqrt(vplus2 * dt) .* eps_vec(:, 2);
end

ST1 = exp(logS1);
ST2 = exp(logS2);

[P, se] = euro_mc_price(ST1, ST2, F, D, K, isCall);

end