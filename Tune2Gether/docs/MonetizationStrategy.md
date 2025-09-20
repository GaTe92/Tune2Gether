# Tune2Gether Monetization Strategy

Revision: 2025-09-15
Owner: (fill name / contact)
Status: Draft (Pre-Revenue Validation Phase)

## 1. Strategic Positioning
Tune2Gether focuses on group music taste aggregation, festival discovery, and real‑world meetup assistance (proximity). Differentiator: privacy-first, on-device taste intelligence + practical planning utility for festival-going friend groups. Goal: Become the default pre-festival planning companion, then layer premium planning and affiliate revenue once engagement proven.

## 2. Guiding Principles
1. Trust First: No sale of personal data; transparent optional data sharing only.
2. Value Before Paywall: Core recommendations & basic group features free to drive adoption.
3. Low Operational Overhead: Delay backend costs until monetization signal (>10% users engage weekly; >25% group creation rate among retained cohort).
4. Incremental Monetization: Introduce revenue streams sequentially; measure, then expand.
5. Clear User Benefit: Each paid feature must reduce planning friction or enhance shared experience.

## 3. Target Users & Segments
| Segment | Description | Pain Points | Value Proposition |
|---------|-------------|-------------|-------------------|
| Core Festival Planners | Friends organizing 1–3 festivals/year | Coordinating tastes, deciding which festival | Unified taste profile & ranked festival shortlist |
| Power Music Sharers | Heavy Spotify users who curate playlists | Time to create balanced group playlists | Automated blended playlist generation |
| Group Trip Organizers | Plan travel & accommodation around events | Fragmented tools (spreadsheets / chats) | Central group planning hub (future) |
| Emerging Artists / Promoters (B2B Light) | Small festival promoters | Reaching matched audiences cheaply | Ethical, aggregated interest insights (opt-in) |

## 4. Value Ladder (Freemium Core → Premium)
| Tier | Features | Rationale |
|------|----------|-----------|
| Free (Acquire) | Spotify auth, personal taste profile, basic friend matches (limit N friends), standard group festival recommendations (limit groups/month), proximity (basic distance buckets), static festival dataset | Showcase core differentiation & build trust |
| Premium (Subscription or Low One-Time Unlock v1) | Unlimited friends & groups, extended future festival horizon (+1 year), advanced recommendation filters (genre exclude, distance placeholder), collaborative playlist auto-generation (weekly), exportable group taste report (PDF), priority dataset refresh | Clear planning/time savings & deeper insight |
| Add-On Packs (Optional later) | Trip planning module (shared schedule, packing checklist), historical taste timeline, advanced proximity analytics (session heatmap) | Modular monetization without bloating base premium |
| B2B / Partner (Phase 3) | Festival interest trend dashboard (aggregated), sponsored but clearly tagged featured festivals, white-label group-matching widget | Diversify revenue; maintain user trust with transparency |

## 5. Revenue Streams Summary
| Stream | Start Phase | Est. Complexity | Privacy Risk | Notes |
|--------|-------------|-----------------|-------------|-------|
| Freemium Upsell (Subscription) | Phase 1.5 (after MAU baseline) | Low | Low | Best recurring base; price-test €1.99–€2.99/mo |
| One-Time Lifetime Unlock (Alternative) | Experiment | Low | Low | Consider if subscription resistance high |
| Playlist Automation Pack (IAP) | Phase 2 | Medium | Low | Compute cost minimal (local) |
| Festival Ticket Affiliate Links | Phase 2 | Medium | Medium | Requires compliance & explicit labeling |
| Travel / Stay Affiliate Links | Phase 2/3 | Medium | Medium | Only for opted-in planning module |
| Sponsored Festival Placement | Phase 3 | Medium | Medium | Must be clearly marked & limited quantity |
| Aggregated Insights (B2B) | Phase 3 | High | Medium | Require aggregation thresholds + DP heuristics |
| Supporter Badge / Patron | Phase 1.5 | Low | Low | Pure voluntary support channel |

## 6. Pricing Hypothesis (Initial)
- Premium Monthly: €2.49
- Premium Annual: €14.99 (2 months free equivalent)
- Lifetime Unlock (A/B test): €29.99 (only if churn risk high)
- Playlist Pack (if standalone): €4.99 one-time
(Specific prices to be A/B tested with price elasticity observation; regional adjustments later.)

## 7. Feature Gating Plan
| Feature | Gate Mechanism | Metric to Unlock in Roadmap |
|---------|---------------|-----------------------------|
| Unlimited Friends | Paywall after N=8 friends | Confirm ≥25% of active users hit limit |
| Extra Group Recommendations | Rate-limit free tier (e.g., 3 new groups/week) | Monitor conversion vs. frustration (retain >85% free) |
| Extended Festival Horizon | Show lock indicator beyond base horizon | Track click intent on locked months |
| Collaborative Playlists | Premium-only button (tooltip explaining value) | Measure tap → conversion funnel |
| Taste Report Export | One-time export credit in free, unlimited in premium | Export usage vs. share virality |

## 8. Metrics & Instrumentation (Planned)
(Only after opt-in analytics + policy update.)
Core KPIs:
- Activation: % new users who add ≥1 friend within 48h
- Group Formation: % weekly active who generate ≥1 group recommendation
- Recommendation Engagement: CTR on festival detail from recommended list
- Conversion Funnel: (Paywall view → trial start → retained past day 7)
- Churn: % premium not renewing (monthly)
- Feature Adoption: Playlist generation usage / premium MAU
Guardrails:
- Opt-out rate for analytics (target <15%)
- Support tickets referencing confusion about paywall (<5% of total)

## 9. Rollout Phases
| Phase | Goal | Milestones |
|-------|------|-----------|
| 0: Validation (Current) | Prove engagement & retention baseline | 30 day retention >20%, avg groups/user/month >2 |
| 1: Light Paywall | Introduce premium gating minimally | Implement paywall UI, friend limit, horizon lock |
| 1.5: Playlist & Export | Add high-utility premium features | Playlist generation stable; export PDF generator |
| 2: Affiliate Layer | Add ticket / travel links | Legal review; clear labeling; opt-in module |
| 3: Partner / Insights | Diversify revenue streams | Aggregation pipeline, DP guard rails, sponsor policy |

## 10. Technical Considerations
- Local-first premium entitlements cached; periodic verification with App Store receipt (no heavy server).
- Use on-device cryptographic receipt signature validation (StoreKit 2) to avoid immediate backend.
- Feature flags to soft-launch paywall UI before enforcing.
- Export (PDF) generation entirely local using SwiftUI rendering.

## 11. Privacy & Compliance Safeguards
| Concern | Mitigation |
|---------|-----------|
| Inference of user preferences sold | Never sell individualized data; aggregate only with k-anonymity (k >= 100) |
| Sponsored bias undisclosed | Hard “Sponsored” label + limited slots (e.g., max 1 per list) |
| Affiliate link tracking | Use anonymous redirect; disclose partner relationship |
| Data Minimization | Keep only genre & artist aggregates; purge raw tokens on logout |

## 12. Risks & Mitigations
| Risk | Impact | Mitigation |
|------|--------|-----------|
| Low Conversion | Revenue shortfall | Broaden value (playlist automation, export), refine gating thresholds |
| User Backlash to Paywall | Churn | Generous free limits, clear messaging, optional supporter tier |
| Affiliate Rejection | Delayed revenue | Diversify partners early, maintain clean UX metrics |
| Data Compliance Issues | Store rejection / trust loss | Early legal review before analytics + affiliate rollout |
| Over-building Before Signal | Wasted dev time | Phase gates tied to metric thresholds |

## 13. Validation Experiments (Pre-Paywall)
1. Soft Lock Indicators: Show “+1 Year (Premium)” teaser; measure taps.
2. Friend Limit Banner A/B: Display limit counter vs silent gating.
3. Playlist Prototype Waitlist: Collect emails (explicit opt-in) to gauge demand.

## 14. Implementation Sequencing (Engineering)
1. Add entitlement & paywall feature flags (no gating).
2. Implement generic PaywallView + mock pricing (hidden route).
3. Add gating logic (friends > 8) behind experiment flag.
4. Integrate StoreKit 2 for real products once metrics thresholds hit.
5. Playlist engine (local) & export (PDF) features.
6. Affiliate link placeholder structure (no live partners) + disclosure component.

## 15. Go / No-Go Criteria for Paywall Launch
- ≥1,000 cumulative sign-ups OR ≥300 WAU
- Group creation rate ≥ 30% of WAU
- >15% of users attempt action beyond proposed free limits
- Positive qualitative feedback (survey N≥30) on value of extended horizon or playlists

## 16. Data Needed (Before Any Paid Launch)
- Cohort retention (Day 1, 7, 30)
- Distribution of friend counts
- Distribution of groups created per active user
- Festival recommendation tap-through rate

## 17. Future Optional Monetization (Defer)
- Real-time micro-location (UWB) premium (only after hardware adoption)
- Cross-platform (web / Android) sync subscription multiplier
- Artist/fan engagement modules (private listening parties)

## 18. Communication & UX
- Dedicated Paywall FAQ in-app (Why Premium? What’s Free?)
- Grace reminders (soft upsell) appear only after high-intent actions (e.g., creating 3rd group in 24h)
- Cancellation survey (1-question) to refine value proposition

## 19. Analytics (When Enabled)
Event naming convention: `domain.action.context` (e.g., `group.create.success`). All analytics events behind a compile-time + runtime flag; noop provider if disabled.

## 20. Roadmap Snapshot (Monetization Only)
| Quarter | Objective | Deliverables |
|---------|-----------|--------------|
| Q4 2025 | Pre-paywall signal | Instrument limits, collect intent taps |
| Q1 2026 | Launch core premium | StoreKit 2, friend limit, horizon gating |
| Q2 2026 | Enhance premium | Playlists, export, affiliate pilot |
| Q3 2026 | Diversify | Sponsored slots, B2B aggregated insights |

## 21. Open Questions
- Friend cap number (8 vs 10) – run experiment.
- Annual vs lifetime pricing cannibalization risk.
- Minimum viable aggregation threshold for insights (k=100 or dynamic?).
- Need for backend sooner for entitlement resilience?

## 22. Sunset / Ethics Triggers
If monetization model pressures dark patterns (e.g., deceptive urgency) or requires invasive data, pivot away. Maintain user trust as core asset.

---
End of document.
