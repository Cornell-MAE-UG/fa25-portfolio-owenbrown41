---
layout: project
order: 0
featured: true
title: "Taming the Sway: A Skyscraper's Tuned Mass Damper"
headline: How a 660-tonne pendulum keeps a skyscraper still
dek: I modeled a tall tower and its tuned mass damper in state space, then showed why tuning the pendulum's length to within a few percent matters as much as its size.
role: "My part: equations of motion, linearization, and modal and frequency analysis. Teammate Luca Welle designed the active control."
pulls:
  - value: "50 → 8.7"
    label: Peak sway amplification, bare tower vs. tuned damper
  - value: "5×"
    label: More damping, from a damper with 2% of the building's mass
  - value: "±10%"
    label: Tuning error that doubles the peak sway again
description: A state-space model of a tall building with a pendulum damper like the one in Taipei 101. I derived and linearized the equations of motion, tuned the pendulum, and showed how it cuts the building's resonant sway about six-fold.
course: MAE 3260
term: Fall 2026
technologies: [MATLAB, State-space modeling, Linearization, Eigenvalue analysis, Frequency response, Feedback control]
image: /assets/images/tmd/resonance.png
card_image: /assets/images/tmd/card.jpg
imagealt: Dynamic amplification of building sway versus frequency. The bare building peaks at 50; with the tuned pendulum the peak splits into two peaks near 8.7.
imagecaption: "The tuned pendulum turns one sharp resonance peak into two shallow ones."
stats:
  - label: Peak sway amplification
    value: "50 → 8.7"
    note: Bare building vs. with tuned damper
  - label: Peak reduction
    value: "15.2"
    unit: dB
    note: About 6× less sway at resonance
  - label: Building damping
    value: "1 → 4.8"
    unit: "%"
    note: Effective damping ratio of each mode
  - label: Tuned pendulum length
    value: "12.7"
    unit: m
    note: Set by Den Hartog's tuning rule
---
## Why this system

Tall buildings are lightly damped. Wind that pushes on a tower at its natural frequency can make it sway at resonance, even when the force is small. The structure stays safe, but people on the upper floors feel it. My dad used to work on the 91st floor of the World Trade Center's South Tower and remembers feeling the building move, which is why I picked this for the MAE 3260 final group project.

Many modern skyscrapers fight this with a **tuned mass damper**: a heavy mass that swings out of phase with the building and soaks up its motion. The most famous one is in Taipei 101, a 660-tonne steel ball hanging between the 87th and 92nd floors. In a pendulum damper the "spring" is gravity, so the damper's natural frequency is set by how long its cables are.

## The model

I modeled the building's first sway mode as a single mass, spring and damper (the equivalent modal mass, stiffness and damping of the tower), with a pendulum hanging inside it. A viscous damper resists the pendulum's motion relative to the building, and an optional actuator *u* sits between the two for active control.

<div class="fig fig-wide"><img src="{{ '/assets/images/tmd/model-sketch.jpg' | relative_url }}" alt="Hand sketch of the model: the building as mass m1 on spring k1 and damper c1, with wind force Fw, a pendulum of length L and mass m2 hanging inside it with damper c2 and actuator u, and the two nonlinear equations of motion written below" loading="lazy"><p class="cap"><span class="fig-num">FIG. 01</span>My sketch of the model: the building's first mode (m₁, k₁, c₁) with a pendulum damper (m₂, L, c₂) and actuator u, plus the two equations of motion.</p></div>

I derived the equations of motion with Lagrange's method, using the kinetic and potential energy of both masses. The building sway *x*₁ and pendulum angle *θ* follow two coupled nonlinear equations, typed out here from the sketch:

<div class="table-scroll"><pre class="eq">(m₁+m₂) x₁″ + m₂L (θ″ cos θ − θ′² sin θ) + c₁x₁′ + k₁x₁ = F_w
m₂L x₁″ cos θ + m₂L² θ″ + m₂gL sin θ = −c₂L² θ′ cos²θ + uL cos θ

(′ = d/dt)</pre></div>

## Linearizing into state space

The sin θ and cos θ terms make the system nonlinear. Near the hanging equilibrium the swing angle is small, so I linearized with sin θ ≈ θ, cos θ ≈ 1 and (dθ/dt)² ≈ 0. That gives a linear second-order system, which I put in state-space form with four states (building sway, pendulum angle, and their rates):

<div class="table-scroll"><pre class="eq">M q″ + C q′ + K q = B_f [F_w, u]ᵀ         q = [x₁, θ]ᵀ

M = [m₁+m₂   m₂L ]    C = diag(c₁, c₂L²)    K = diag(k₁, m₂gL)
    [ m₂L   m₂L² ]

x′ = A x + B [F_w, u]ᵀ   A = [   0       I   ]    x = [x₁, θ, x₁′, θ′]ᵀ
                             [ −M⁻¹K  −M⁻¹C ]</pre></div>

A nice check fell out of this: once linearized, the pendulum acts exactly like a spring with stiffness *k*₂ = *m*₂*g*/*L*. So "tuning" a pendulum damper just means choosing its length.

## Tuning the pendulum

Den Hartog's classical rules give the best damper frequency and damping for a given mass ratio μ = *m*₂/*m*₁. The best frequency ratio is 1/(1+μ), just under the building's own frequency, and the best damping ratio is √(3μ / 8(1+μ)³). I used Taipei 101's published damper mass and assumed the rest, since the tower's actual modal properties aren't public.

<div class="table-scroll"><table class="spec">
<thead><tr><th>Parameter</th><th>Source</th><th class="num">Value</th></tr></thead>
<tbody>
<tr><td>Building first-mode period</td><td>Assumed, typical for a ~500 m tower</td><td class="num">7.00 s</td></tr>
<tr><td>Building damping ratio</td><td>Assumed</td><td class="num">1%</td></tr>
<tr><td>Damper mass</td><td>Taipei 101</td><td class="num">660 t</td></tr>
<tr><td>Mass ratio μ</td><td>Assumed</td><td class="num">0.02</td></tr>
<tr><td>Optimal frequency ratio</td><td>Computed</td><td class="num">0.980</td></tr>
<tr><td>Optimal damper damping ratio</td><td>Computed</td><td class="num">0.084</td></tr>
<tr class="hl"><td>Pendulum length</td><td>Computed</td><td class="num">12.67 m</td></tr>
</tbody>
</table></div>

## What the eigenvalues show

The eigenvalues of A give each mode's natural frequency and damping. The bare building has one mode with only 1% damping, so its poles sit almost on the imaginary axis. Adding the pendulum splits that into two modes, one a bit slower (7.51 s period) and one a bit faster (6.66 s), and pulls both pole pairs to the left. Damping rises to about 4.8% in each mode, nearly five times more, from a damper that adds only 2% to the building's mass.

<div class="fig-grid fig-grid-fit"><div class="fig"><img src="{{ '/assets/images/tmd/poles.png' | relative_url }}" alt="Pole map: the bare building's two poles sit near the imaginary axis; the four poles with the damper sit farther left" loading="lazy"><p class="cap"><span class="fig-num">FIG. 02</span>Poles move left once the damper is added.</p></div><div class="fig"><img src="{{ '/assets/images/tmd/bode.png' | relative_url }}" alt="Bode plot of wind force to building sway, with and without the damper" loading="lazy"><p class="cap"><span class="fig-num">FIG. 03</span>Bode plot: the sharp peak and abrupt phase flip both soften.</p></div></div>

## Resonance

To judge the damper the way a structural engineer would, I plotted the **dynamic amplification**: how many times larger the sway is than the static deflection the same force would cause. At resonance the bare building amplifies it by 1/(2ζ) = 50. The tuned pendulum replaces that single spike with two much smaller peaks of about 8.7 on either side, a 15.2 dB drop (see the plot at the top of this page).

## How picky is the tuning?

Very. I reran the analysis with the pendulum tuned 10% too low and 10% too high (cables 15.6 m or 10.5 m instead of 12.7 m). Either way, one peak grows back to 17–19, about double the optimum. That's still better than no damper, but a building's natural frequency drifts with occupancy, temperature and age, so a passive damper won't stay perfectly tuned.

<div class="fig fig-wide"><img src="{{ '/assets/images/tmd/tuning.png' | relative_url }}" alt="Sway amplification for the optimally tuned pendulum and for pendulums tuned 10 percent low and high" loading="lazy"><p class="cap"><span class="fig-num">FIG. 04</span>A 10% tuning error roughly doubles the peak sway.</p></div>

## Adding feedback (Luca's half)

That sensitivity is why we tried active control. Luca added an actuator between the building and the pendulum and fed back the building's sway. Proportional control moved the two peaks away from the building's frequency and cut sway under resonant wind from 2.78 cm to 0.65 cm with about 13 kN of force. Derivative feedback backfired: because the actuator pushes the building and pendulum equally hard, damping one mode undamped the other.

<div class="table-scroll"><table class="spec">
<thead><tr><th>Wind at the building's natural frequency</th><th class="num">Bare</th><th class="num">Passive damper</th><th class="num">Active (P)</th></tr></thead>
<tbody>
<tr><td>Peak sway amplification</td><td class="num">50.0</td><td class="num">8.72</td><td class="num">6.75</td></tr>
<tr class="hl"><td>Building sway amplitude</td><td class="num">18.7 cm</td><td class="num">2.78 cm</td><td class="num">0.65 cm</td></tr>
<tr><td>Actuator force</td><td class="num">–</td><td class="num">–</td><td class="num">13 kN</td></tr>
</tbody>
</table></div>

## What I learned

- **Linearization isn't just a math trick.** Once linearized, the pendulum is just a spring set by its length, which made the design choice obvious.
- **Eigenvalues tell you most of the story** before you run a single simulation. The pole map predicted the split, softened resonance before I plotted the frequency response.
- **Optimal is fragile.** The best passive design loses half its benefit with a 10% tuning error, which is a good argument for feedback.
- **Write code that runs anywhere.** My first version needed MATLAB's Control System Toolbox, which my laptop didn't have, so I rewrote the frequency response, mode table and simulations in core MATLAB.

<div class="note"><span class="mono">Code</span><p>Download the MATLAB: <a href="{{ '/assets/files/TMD_PartA.m' | relative_url }}">TMD_PartA.m</a> (my modeling and resonance analysis) and <a href="{{ '/assets/files/TMD_PartB.m' | relative_url }}">TMD_PartB.m</a> (control and simulation). Core MATLAB only, no toolboxes.</p></div>
