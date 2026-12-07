function [ST, STa, V, Va, What, W] = rb_sim(theta, T, FT, X1, Zp)
% Rough Bergomi terminal prices for one expiry, with antithetic copies.
%
% INPUTS
% theta: [xi0, H, eta, rho]. Row vector.
% T: time to maturity. Scalar.
% FT: forward price for maturity T. Scalar.
% X1: L1 * Z, unit-grid samples of [What; W], 2N x M/2 (L1 from rb_cov).
% Zp: standard normals for W_perp, N x M/2.
%
% OUTPUT
% ST: terminal prices, column vector, M/2 paths.
% STa: antithetic terminal prices (-X1, -Zp), column vector, M/2 paths.
% V, Va: variance at left points t_0..t_(N-1), N x M/2 (for the checks).
% What, W: rescaled What and W at t_1..t_N, N x M/2 (for the checks).
%
% EXAMPLE
% N = 100; M = 20000; X1 = rb_cov(0.1, N) * randn(2 * N, M / 2);
% [ST, STa] = rb_sim([0.04 0.1 1.9 -0.9], 0.5, 100, X1, randn(N, M / 2));
%

xi0 = theta(1);
H   = theta(2);
eta = theta(3);
rho = theta(4);
N   = size(Zp, 1);
dt  = T / N;
tL  = (0:N - 1)' * dt;

% rescale the unit grid to horizon T.
What = T^H * X1(1:N, :);
W    = sqrt(T) * X1(N + 1:2 * N, :);

% original paths (sign +1) and antithetic copies (sign -1).
for sgn = [1, -1]
    m   = size(W, 2);
    Vl  = xi0 * exp(eta * sgn * [zeros(1, m); What(1:N - 1, :)] - 0.5 * eta^2 * tL.^(2 * H));
    dW  = sgn * diff([zeros(1, m); W]);
    dWp = sgn * sqrt(dt) * Zp;
    S   = FT * exp(sum(-0.5 * Vl * dt + sqrt(Vl) .* (rho * dW + sqrt(1 - rho^2) * dWp), 1))';
    if sgn == 1
        ST = S;  V = Vl;
    else
        STa = S; Va = Vl;
    end
end
end
