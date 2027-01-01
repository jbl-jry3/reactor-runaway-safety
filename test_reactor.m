function tests = test_reactor
% Checks the model against answers that can be worked out by hand.
% Run with: runtests
    tests = functiontests(localfunctions);
end

function testNoCoolingMatchesHandCalculation(testCase)
% With no cooling, all the reaction heat warms the mixture.
    [~, T] = simulate_reactor(65, 0, Inf);
    hand_rise = 100000 * 3000 / 1.8e6;      % 166.7 °C
    verifyEqual(testCase, max(T) - 65, hand_rise, 'AbsTol', 0.01)
end

function testEnergyIsConserved(testCase)
% Heat gained by the mixture equals heat released, at every time step.
    [~, T, C] = simulate_reactor(65, 0, Inf);
    verifyEqual(testCase, T - 65, 100000 * (3000 - C) / 1.8e6, 'AbsTol', 0.01)
end

function testStrongCoolingMatchesFirstOrderDecay(testCase)
% With very strong cooling the temperature is constant, so C = C0*exp(-k*t).
    [t, ~, C] = simulate_reactor(65, 2e5, Inf);
    k = 8.7e7 * exp(-80000 / (8.314 * 338.15));
    verifyEqual(testCase, C, 3000 * exp(-k*t), 'RelTol', 0.01)
end

function testRunawayStartsBetween70And71(testCase)
    [~, T70] = simulate_reactor(70, 2000, Inf);
    [~, T71] = simulate_reactor(71, 2000, Inf);
    verifyLessThan(testCase, max(T70), 120)
    verifyGreaterThan(testCase, max(T71), 150)
end

function testCoolingFailureCausesRunaway(testCase)
% A batch that is safe with cooling passes 120 °C once the cooling stops.
    [~, T] = simulate_reactor(65, 2000, Inf);
    [t, Tf] = simulate_reactor(65, 2000, 3600);
    verifyLessThan(testCase, max(T), 120)
    verifyGreaterThan(testCase, max(Tf), 120)
    verifyGreaterThan(testCase, t(find(Tf >= 120, 1)), 3600)
end
