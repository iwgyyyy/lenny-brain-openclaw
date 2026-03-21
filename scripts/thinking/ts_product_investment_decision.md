# Product Investment Decision

> **Applicable scenarios**: When you need to decide which features to invest product resources in and which to cut
> **Sources**: Comprehension Over Friction (depth=3) + Utility Curve (depth=3) + DRICE (intermediate) + Feature Sunsetting (intermediate)
> **Invocation evidence**: Initial compilation, no actual invocation records yet
> **Compiled at**: 2026-03-20

## Steps

1. **Diagnose the True Cause (Comprehension > Friction)**: When users don't use a feature, don't rush to "reduce friction"
   - Stewart Butterfield's insight: the primary reason users don't use a product is not "too hard to use" but "don't understand why they should use it"
   - Tilt your umbrella metaphor: tilt your umbrella — shift your angle, re-experience your product from the user's perspective
   - First ask: is the user "aware but finds it hard to use" or "doesn't understand what this thing can do for them at all"?
   - If it's a comprehension problem → invest in onboarding and messaging, not feature polishing

2. **Locate Position on the Curve (Utility Curve)**: For each existing feature, determine its position on the user value S-curve
   - **Early stage** (user just started using, value perception hasn't kicked in): needs investment, but risk is it may never take off
   - **Steep ascent stage** (user becomes increasingly dependent): this is the highest ROI interval — resources should concentrate here
   - **Plateau stage** (value has capped, further investment has minimal marginal returns): maintain only, don't add investment
   - Key judgment: team intuition often overestimates plateau-stage feature value (because many people use it) and underestimates ascent-stage feature potential

3. **Prioritize (DRICE)**: For the filtered investment candidates, rank using the DRICE framework
   - D (Delight): how much user delight can this feature deliver?
   - R (Revenue): impact on revenue?
   - I (Impact): scale of users affected?
   - C (Cost): implementation cost?
   - E (Evidence): how much data supports this judgment?
   - Don't pursue precise scoring — relative ranking is sufficient. DRICE's value is forcing you to think across multiple dimensions rather than relying on intuition

4. **Identify What to Cut (Feature Sunsetting)**: Final review — which features should be retired
   - Plateau stage + low usage = retirement candidate
   - Maintenance cost > user value = retirement candidate
   - "We built it so we shouldn't waste it" is not a reason to keep — sunk cost fallacy is the leading cause of product bloat
   - Retirement process: advance notice → data export → graceful degradation → reclaim resources

## Your Unique Perspective

The most common mistake in product decisions isn't "doing the wrong thing" but "doing a little bit of everything." The most counterintuitive aspect of Butterfield's Utility Curve framework is: those "everyone uses" mature features (plateau stage) are precisely the least worth continuing to invest in, while features "not many use yet but growing fast" (ascent stage) are where resources should go. DRICE helps you quantify this intuition into comparable dimensions.
