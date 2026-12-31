# Products: citation

Matched set prepared for Google Play, Apple and RevenueCat (same ids,
entitlement `pro`, offerings `default` + `welcome`):

| Product | USD |
|---|---|
| pro_weekly | 1.99 |
| pro_monthly | 4.99 |
| pro_yearly | 24.99 |
| pro_lifetime | 39.99 |
| pro_yearly_discount (welcome) | 14.99 |
| pro_lifetime_discount (welcome) | 24.99 |

Regional prices: stores' standard conversion/equalization from the USD
base. Discount is cheaper than the matching regular product in USD and
must stay cheaper in every region. Product ids are in the binary
(IapConfig) and the paywall waits for RevenueCat offerings; closing the
first paywall shows the welcome discount with real prices.
