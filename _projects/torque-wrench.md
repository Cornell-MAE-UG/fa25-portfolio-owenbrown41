---
layout: project
order: 3
title: Torque Wrench Design
description: A 3/8 in drive torque wrench rated for 600 in-lbf, designed for MAE 3270.
course: MAE 3270
term: Fall 2026
technologies: [Ansys Mechanical, Granta EduPack, MATLAB]
image: /assets/images/torque-wrench/fem-total-deformation.jpg
card_image: /assets/images/torque-wrench/card.jpg
imagealt: Ansys total deformation contour on the torque wrench
stats:
  - label: Deflection at rated torque
    value: "1.2"
    unit: in
  - label: Peak handle stress
    value: "42.9"
    unit: ksi
  - label: Safety factor, yielding
    value: "3.03"
  - label: Safety factor, fatigue
    value: "1.85"
---
## Results

**1.** Here is my matlab script output for the hand calculations of the base design

<div class="fig"><img src="{{ '/assets/images/torque-wrench/baseline-hand-calc.png' | relative_url }}" alt="MATLAB command window output for the baseline hand calculations" loading="lazy"></div>

**2.** Here is the ansys analysis of the file given

<div class="fig fig-wide"><img src="{{ '/assets/images/torque-wrench/baseline-fem-stress.jpg' | relative_url }}" alt="Ansys maximum principal stress contour for the baseline wrench" loading="lazy"></div>

<div class="fig fig-wide"><img src="{{ '/assets/images/torque-wrench/baseline-fem-deformation.jpg' | relative_url }}" alt="Ansys total deformation contour for the baseline wrench" loading="lazy"></div>

## Questions

**1.** The hand calculation will always give a lower value of maximum stress than the ansys solution will give us because the hand calculations dont take into account the localized stress near the ⅜ inch square drive and the fixed constraints make the stress much higher at that location.

**2.** The hand calculation for deflection of the beam is based on an idealized cantilever beam that has no shear deformation. Even with this the estimated value of .421in is not far off from what we see in analysts saying that our solution is generally on the right track with the ansys value giving 0.46 inches as the deflection at the end.

## New Design

**1.** Here is the design of my new wrench.

<div class="fig fig-wide"><img src="{{ '/assets/images/torque-wrench/cad-full.jpg' | relative_url }}" alt="CAD model of the new wrench" loading="lazy"></div>

<div class="fig fig-wide"><img src="{{ '/assets/images/torque-wrench/dimensions.jpg' | relative_url }}" alt="Dimensioned drawing of the new wrench with top, side and detail views" loading="lazy"></div>

**2.** I chose to use Ti-12Mo-6Zr-2Fe for the wrench as it has a high yield strength for its youngs modulus. I wanted to maximize the yield strength so that we would be able to use the wrench for a long time without it failing and it needs to be able to deflect under the applied loading. The titanium we used has a Young's modulus of 13.1 × 10⁶ psi and a fracture toughness of 80.1 ksi√in which should perform far better than M42 steel for this use case. It is less than half as stiff and can carry nearly three times the stress.

<div class="fig"><img src="{{ '/assets/images/torque-wrench/granta-chart.jpg' | relative_url }}" alt="Granta chart of yield strength against Young's modulus for metals" loading="lazy"></div>

**3.** In ansys we fixed the ⅜ in square drive and put the force on the handle part of our bar before we solve for the deflection and stress. I put the load in the y direction and made sure that the moment at the square drive was 600lb in

<div class="fig fig-wide"><img src="{{ '/assets/images/torque-wrench/fem-loads.jpg' | relative_url }}" alt="Ansys model showing the fixed support on the drive and the force on the handle" loading="lazy"></div>

**4.** Normal stress for the handle was a better calculation than for the whole bar because of the stress concentration at the square drive. We see that the peak stress in this loading configuration is 42.9Ksi and it decreases linearly along the handle.

<div class="fig fig-wide"><img src="{{ '/assets/images/torque-wrench/fem-stress-handle.jpg' | relative_url }}" alt="Ansys maximum principal stress contour on the handle of the new wrench" loading="lazy"></div>

**5.** Summary of FEM results: under the rated 600lb in torque the ansys model of my wrench gives a peak normal stress in the handles of 42.9ksi located at the neck where the head blends into the handle. The calculation predicted 40.4ksi which is only 6% off. Using the FEM handle stress the safety factors are 3.03 against yielding and 4.7 against crack growth, both exceeding the requirement of 2. It has a 1.85 factor of safety against fatigue which also satisfies the requirement of 1.5 so the handle meets all three requirements. The max normal stress on the whole part is 94.7ksi at the base of the square drive which comes from the full torque passing though a small section of the drive and this number depended heavily on the mesh and will be left out of our overall analysis. The point load deflection in at the handle is 1.2 inches which meets the 1in deflection requirement at the rated torque.

<div class="fig fig-wide"><img src="{{ '/assets/images/torque-wrench/fem-deflection-load-point.jpg' | relative_url }}" alt="Ansys deflection result at the load point of the new wrench" loading="lazy"></div>

## Reflection

**1.** In a design that I’d manufacture and sell I would prioritize the ergonomics of the wrench. For people that are working with tools all the time It is important that what they are working with is easy and safe to use repeatedly. People generally want to buy aesthetic looking tools that work well and are easy to use so I'd prioritize the grip and size of the handle in my design. The material that I chose takes a lot of energy to produce and Granta flags my allowance as one that contains more than 5% critical elements so the supply and footprint of this wrench goes beyond whether or not it is recyclable. Also I chose a material that is specialty grade so the machining time and tooling wear on the machines would drive the price up even making me reconsider my material selection.

**2.** Some additional knowledge I would need to fully design and make this wrench is how to design and calibrate the indicator bar and scale. I also have no experience with machining and would like to understand when it makes more sense to machine vs forge a wrench like this. Lastly, I need to understand the standards that torque tools have for accuracy and testing in order to finish this product and sell it.

**3.** There are many places other than AI and google that I could use to find the requisite knowledge and skills. For example I could read the governing standards for hand torque tools and reference engineering handbooks like the ASM Handbook, Machinery’s Handbook and Peterson’s Stress Concentration Factors. When working with a manufacturer I would get property data and advice directly from the material suppliers and heat treaters to better understand the material im working with. To understand practicality I would have to talk to machinists and experienced design engineers about what is practical to make.

**4.** I think that lifelong learning is essential for engineers and honestly all people. Every problem that you approach with the intention to solve will throw things at you that you have never seen before and you need to be ready to identify your weaknesses and improve upon them. The world is constantly changing and evolving in this day and age you have to be constantly learning and adapting to be successful. New software updates, standards, and way of doing things get introduced to the world every day and it is important to be constantly updated in order to be equipped to solve modern complex problems.
