% fig_vol_paths: one rough Bergomi sqrt(V_t) path vs one Heston sqrt(v_t)
% path over 1 year, both starting at sqrt(xi0), for the "roughness" slide.
% Run from the run/ folder; saves results/figures/vol_paths.png.
addpath(genpath('..'));
theta = [0.04, 0.1, 1.9, -0.9];       % xi0, H, eta, rho
heston = [2, 0.04, 0.5];              % kappa, theta, delta (v0 = xi0)
N = 500;
T = 1;
dt = T / N;
t  = (0:N)' * dt;
rng(2026);

% rough Bergomi: variance on the grid from What = T^H * L1 * Z.
X1   = rb_cov(theta(2), N) * randn(2 * N, 1);
What = [0; T^theta(2) * X1(1:N)];
Vr   = theta(1) * exp(theta(3) * What - 0.5 * theta(3)^2 * t.^(2 * theta(2)));

% Heston: full-truncation Euler, as in the lab code.
vh = zeros(N + 1, 1);
vh(1) = theta(1);
for i = 1:N
    v = max(vh(i), 0);
    vh(i + 1) = vh(i) + heston(1) * (heston(2) - v) * dt + heston(3) * sqrt(v * dt) * randn;
end

figure;
plot(t, 100 * sqrt(Vr), t, 100 * sqrt(max(vh, 0)), 'linewidth', 1);
xlabel('t (years)');
ylabel('volatility (%)');
legend(sprintf('rough Bergomi (H = %.1f)', theta(2)), 'Heston');
title('Volatility paths');
grid on;
print('-dpng', '-r150', fullfile('..', 'results', 'figures', 'vol_paths.png'));
