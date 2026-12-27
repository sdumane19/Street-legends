# CROSSROADS: CITY LEGENDS

An original open-world driving and city-life game built with **Godot 4**. This repository is separate from GLOBAL SOCCER LEAGUE 27.

## Current foundation
- Godot 4 project configured for the mobile-friendly Compatibility renderer.
- Starter city block plus a connected outer street ring, four larger buildings and a small park.
- Six walking pedestrian characters and four looping ambient traffic cars.
- Third-person player controller with walking, sprinting, gravity and mouse camera control.
- Drivable starter car with acceleration, reverse, braking, steering, wheel spin and a chase camera.
- Press **E** near the car to enter or exit; use **WASD / Arrow keys** to move and drive.
- Android touch HUD: left-side directional pad, swipe the right side to look around, and use the SPRINT / BRAKE and ENTER / EXIT buttons.
- Fictional district load-shedding events that switch streetlights off and on.

## Run it
1. Install Godot 4.3 or newer.
2. Clone this repository.
3. In Godot, choose Import and select this folder's `project.godot`.
4. Press F5 to run the main scene.

## Controls
- WASD / Arrow keys: Move and drive
- Shift: Sprint
- E: Enter / exit the starter car
- Hold right mouse button: Capture mouse and look around
- Escape: Release mouse
- Android: on-screen touch controls appear automatically

## Roadmap
1. Test and tune vehicle handling, then improve pedestrian models and animations.
2. Add more traffic behavior, pedestrian variety and connected neighbourhoods.
3. Add fictional story missions, jobs and city activities.
4. Add vehicle customization, garages, properties and travel systems.
5. Explore multiplayer only after the single-player foundation is stable.

## Design principles
- Original world, characters, missions and branding.
- No advertisements.
- Build a compact, playable foundation first; expand in tested milestones.
- Fictional missions are for entertainment and do not provide real-world criminal instructions.

A polished, enormous open world with the scale and fidelity of a major AAA release takes a large team and years of production. This project will grow through smaller playable milestones, with performance considered for Android from the beginning.

**Testing note:** Recent code changes have been committed to GitHub, but they still need to be opened and tested in Godot on desktop and Android.