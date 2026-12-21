# DM Beauty: Google Play listing

Copy each part into Play Console. Character limits are Google's.

## Main store listing

**App name** (30 max)

```
DM Beauty: Hair & Cosmetics
```

**Short description** (80 max)

```
Wigs, braids, makeup and skin care, delivered across Ethiopia. Pay on delivery.
```

**Full description** (4,000 max)

```
DM Beauty is the easy way to shop hair and beauty products in Ethiopia. Browse wigs, bundles, braiding hair, hair care, makeup, skin care, nails and fragrance, then order in a few taps and pay when it arrives.

WHAT YOU CAN SHOP
• Hair & wigs: lace front wigs, bundles and closures
• Braids: pre-stretched braiding hair and more
• Hair care: oils, butters and treatments
• Makeup, skin care, nails and fragrance

EASY ORDERING
• Search by name or brand, or browse by category
• See photos, prices, ratings and how many are left in stock
• Save the products you love and come back to them later
• Flash deals and offers on the home screen

PAY THE WAY YOU WANT
• Cash on delivery
• telebirr
• CBE Birr

DELIVERY ACROSS ETHIOPIA
• Same day or next day delivery in Addis Ababa
• Delivery in 2–4 business days to Adama, Bahir Dar, Dire Dawa, Gondar, Hawassa, Jimma, Mekelle, Dessie and Harar
• Free delivery on orders over ETB 10,000
• See the delivery fee before you place your order

GIFT WRAPPING
Sending a gift? Add gift wrapping with a handwritten card at checkout.

STAY UPDATED
Get notified about new arrivals, price drops and deals.

Questions or feedback? Email us at gemedatam@gmail.com.
```

## App details

| Field | Value |
| :-- | :-- |
| App category | Shopping |
| Tags | Shopping, Beauty |
| Contact email | gemedatam@gmail.com |
| Website | Leave empty, or https://dm-backend-69q7.onrender.com/privacy |
| Privacy policy | https://dm-backend-69q7.onrender.com/privacy |
| Account deletion URL | https://dm-backend-69q7.onrender.com/delete-account |

## Graphics

| Asset | Size | Source |
| :-- | :-- | :-- |
| App icon | 512 × 512 PNG | Export from the launcher icon artwork |
| Feature graphic | 1024 × 500 PNG/JPG | Still needed: logo and name on the plum (#9C2A5B) or white background |
| Phone screenshots | 2 to 8 images | `docs/screenshots/`. Suggested order: 05 shop, 07 product, 09 cart, 10 checkout, 08 saved, 13 notifications, 01 login |

## App content answers

**Ads:** No, the app does not contain ads.

**Target audience:** 18 and over (or 13 and over). Not designed for children.

**Content rating questionnaire:** Category "Utility, productivity, communication or other" (shopping). Answer No to violence, sexual content, language, drugs and gambling. Users do not interact with each other. The app shares no location. Expected result: Everyone / PEGI 3.

**News app:** No. **Government app:** No. **Financial features:** None (payment is cash on delivery or by the customer's own wallet outside the app).

**App access:** Some features need sign-in. Give reviewers these steps:

```
Phone sign-in: enter any Ethiopian number, e.g. 0911000000, tap Send code, then enter 123456.
Email sign-in: hana@example.com / demo1234
```

### Data safety

**Does your app collect or share user data?** Yes, it collects data. It does not share data with third parties (service providers acting for us do not count as sharing).

**Is all data encrypted in transit?** Yes (HTTPS).

**Can users request deletion?** Yes, at https://dm-backend-69q7.onrender.com/delete-account

| Data type | Collected | Shared | Required? | Purpose |
| :-- | :-- | :-- | :-- | :-- |
| Name | Yes | No | Required for orders | App functionality |
| Phone number | Yes | No | Required for orders | App functionality |
| Address (city and delivery address) | Yes | No | Required for orders | App functionality |
| Purchase history (order items and totals) | Yes | No | Required for orders | App functionality |
| Other user-generated content (rider note, gift message) | Yes | No | Optional | App functionality |

Not collected: email address and passwords (kept on the phone only in this version), location, contacts, photos, payment card details, device IDs, analytics, crash logs.

Update this section when real sign-in is added, because email and phone will then be sent to the server.
