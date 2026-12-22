"""Digital Mondo pricing: one source for every price on the site.

Simple pricing (December 2026):
- One monthly plan in three sizes. Every plan includes local SEO, reputation (reviews) and social media.
- Websites at a fixed one-time price, in three sizes.
"""
import json
from html import escape

# Monthly plans. Each one includes all three services.
TIERS = ["Basic", "Growth", "Pro"]
SERVICES = [("smm", "Social media", "SMM"), ("seo", "Local SEO", "SEO"), ("orm", "Reputation", "ORM"), ("report", "Reporting", "Report")]

PLANS = [
    {"name": "Basic", "price": 400, "for": "Get found, get reviewed, stay active.",
     "smm": "1 platform, 8 posts a month, photos or Reels in any mix, captions and scheduling",
     "seo": "Google Business Profile optimized, 4 profile posts a month, 10 directory listings",
     "orm": "Google, Facebook and Yelp monitored, replies to 20 reviews a month, bad-review alerts",
     "report": "One simple monthly report"},
    {"name": "Growth", "price": 799, "for": "The plan most local businesses need.", "popular": True,
     "smm": "2 platforms, 14 posts a month, photos or Reels in any mix, weekly Stories, comment replies",
     "seo": "Everything in Basic, on-page SEO for 5 pages, 25 directories, 1 article a month",
     "orm": "Unlimited review replies, review request links and QR cards, bad reviews answered in 24 hours",
     "report": "Monthly report and a 20-minute check-in call"},
    {"name": "Pro", "price": 1499, "for": "Busy businesses that want it all handled.",
     "smm": "3 platforms, 20 posts a month, photos or Reels in any mix, daily comments and DMs, boosted posts managed",
     "seo": "Everything in Growth, plus 2 articles a month, local link building, technical fixes, AI search checks",
     "orm": "Everything in Growth, up to 3 locations, reviews shown on your website, quarterly customer sentiment report",
     "report": "Monthly report and a strategy call"},
]

# Websites at a fixed one-time price.
SITES = [
    {"name": "Starter Site", "price": 499, "for": "Get online fast.",
     "items": ["Up to 3 pages", "Mobile-friendly design in your colors", "Contact form, click-to-call and Google Map", "Basic SEO setup", "1 round of changes", "Live in about 7 days"]},
    {"name": "Business Site", "price": 1299, "for": "The site most businesses need.", "popular": True,
     "items": ["Up to 8 pages", "Booking or quote request form", "Copy written for every page", "On-page SEO and Google Analytics", "2 rounds of changes", "Live in about 14 days"]},
    {"name": "Premium Site", "price": 2499, "for": "A full site that sells.",
     "items": ["Up to 15 pages", "Online booking, ordering or a small shop", "Blog set up with the first 2 articles", "Speed, SEO and review showcase", "3 rounds of changes", "30 days of free edits after launch"]},
]

RULES = [
    "Every monthly plan includes all three: local SEO, reviews and social media.",
    "Month to month, with 30 days' notice to stop.",
    "Ad spend, your domain and website hosting are paid by you, in your name.",
    "Anything else (ads, email, extra locations) is quoted separately.",
]

LOW = PLANS[0]["price"]          # lowest monthly price
SITE_LOW = SITES[0]["price"]     # lowest website price
BY_NAME = {p["name"]: p for p in PLANS}
SITE_BY_NAME = {s["name"]: s for s in SITES}


def money(n):
    return f"${n:,}"


# Square checkout links (monthly plans are subscriptions, websites are paid in full upfront).
PAY_PLAN = {
    "Basic": "https://square.link/u/WXMd0bZX",
    "Growth": "https://square.link/u/Eo0pDEsE",
    "Pro": "https://square.link/u/TlUxgQe1",
}
PAY_SITE = {
    "Starter Site": "https://square.link/u/ZcGv83aM",
    "Business Site": "https://square.link/u/DA4WTkdK",
    "Premium Site": "https://square.link/u/bfLmIHI5",
}


def _card(name, price, unit, for_, lines, pop, label, combo=False, pay=None, cta=None):
    href = pay or "contact.html"
    extra = ' target="_blank" rel="noopener"' if pay else ""
    text = cta or f"Choose {name}"
    return (f'<article class="tier{" combo" if combo else ""}{" pop" if pop else ""}">'
            f'<div class="tier-top"><span class="tier-name">{escape(name)}</span>{"<span class=badge>Recommended</span>" if pop else ""}</div>'
            f'<div class="tier-price">{money(price)}<small>{unit}</small></div>'
            f'<p class="tier-for">{escape(for_)}</p><ul>{lines}</ul>'
            f'<a class="btn{"" if pop else " ghost"}" href="{escape(href)}"{extra} data-label="{escape(label)}">{escape(text)}</a></article>')


PAY_NOTE = ('<p class="pay-note">Secure checkout with Square. Choose <b>Subscription</b> there so your plan renews each month. '
            'By subscribing you agree to the <a href="terms.html">Terms of Service</a>.</p>')
SITE_NOTE = ('<p class="pay-note">Secure checkout with Square, paid once in full before work starts. '
             'By paying you agree to the <a href="terms.html">Terms of Service</a>. Not sure yet? <a href="contact.html">Start with a free audit</a>.</p>')


def monthly_html():
    """The three monthly plans, each listing social, SEO, reviews and reporting."""
    cards = ""
    for p in PLANS:
        lines = "".join(f'<li><b>{escape(short)}</b> {escape(p[key])}</li>' for key, short, _ in SERVICES)
        cards += _card(p["name"], p["price"], "/month", p["for"], lines, p.get("popular"),
                       f'{p["name"]} plan, {money(p["price"])}/month', combo=True, pay=PAY_PLAN[p["name"]], cta="Subscribe to " + p["name"])
    return f'<div class="tiers">{cards}</div>' + PAY_NOTE


def sites_html():
    """The three websites at a fixed one-time price."""
    cards = ""
    for s in SITES:
        lines = "".join(f"<li>{escape(x)}</li>" for x in s["items"])
        cards += _card(s["name"], s["price"], " one time", s["for"], lines, s.get("popular"),
                       f'{s["name"]}, {money(s["price"])} one time', pay=PAY_SITE[s["name"]], cta="Pay for " + s["name"])
    return f'<div class="tiers">{cards}</div>' + SITE_NOTE


def rules_html():
    return '<ul class="rules">' + "".join(f"<li>{escape(r)}</li>" for r in RULES) + "</ul>"


def service_plans_html(key):
    """For a service page: what this service includes in each plan, with the plan price.
    key is one of smm, seo, orm, or web for the website page."""
    if key == "web":
        return sites_html()
    short = dict((k, s) for k, s, _ in SERVICES)[key]
    cards = ""
    for p in PLANS:
        others = [s for k, s, _ in SERVICES if k not in (key, "report")]
        lines = (f'<li><b>{escape(short)}</b> {escape(p[key])}</li>'
                 f'<li><b>Also included</b> {escape(" and ".join(o if o.startswith("Local") else o.lower() for o in others))}, plus {escape(p["report"][0].lower() + p["report"][1:])}</li>')
        cards += _card(p["name"], p["price"], "/month", p["for"], lines, p.get("popular"),
                       f'{p["name"]} plan, {money(p["price"])}/month', combo=True, pay=PAY_PLAN[p["name"]], cta="Subscribe to " + p["name"])
    return f'<div class="tiers">{cards}</div>' + PAY_NOTE


def plans_json():
    """Plan prices for page scripts (health check)."""
    return json.dumps({"plans": {p["name"]: p["price"] for p in PLANS}, "sites": {s["name"]: s["price"] for s in SITES}},
                      separators=(",", ":"))
