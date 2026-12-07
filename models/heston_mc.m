function [P, se] = heston_mc(theta, F, D, T, K, is_call, M, N)
% heston mc price with antithetic
% theta = [v0 kappa theta_v delta rho]

% params
v0 = theta(1);
kappa = theta(2);
theta_v = theta(3);
delta = theta(4);
rho = theta(5);

% inputs to columns
K = K(:);
is_call = logical(is_call(:));
if isscalar(is_call)
    is_call = repmat(is_call, size(K));
end

% initial state, path 1 and antithetic path 2
dt = T/N;
M2 = round(M/2);
S1 = F*ones(M2, 1);
S2 = F*ones(M2, 1);
sigma1 = sqrt(v0)*ones(M2, 1);
sigma2 = sqrt(v0)*ones(M2, 1);

% simulate
for i = 1:N
    eps = mvnrnd([0 0], [1 rho; rho 1]*dt, M2);

    S1 = S1.*exp(-0.5*sigma1.^2*dt+sigma1.*eps(:, 1));
    var1 = sigma1.^2+kappa*(theta_v-sigma1.^2)*dt+delta*sigma1.*eps(:, 2);
    sigma1 = sqrt(max(var1, 1e-6));

    S2 = S2.*exp(-0.5*sigma2.^2*dt-sigma2.*eps(:, 1));
    var2 = sigma2.^2+kappa*(theta_v-sigma2.^2)*dt-delta*sigma2.*eps(:, 2);
    sigma2 = sqrt(max(var2, 1e-6));
end

% price
[P, se] = euro_mc_price(S1, S2, F, D, K, is_call);
end
