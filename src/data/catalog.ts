import { AtelierProfile, FitProfile, Measurements, Outfit } from "../types";

export const HERO_ATELIER_IMAGE =
  "https://luzige.com/wp-content/uploads/2025/02/Luzige-cOUTURE.jpg";

export const LUZIGE_LOGO_IMAGE =
  "https://luzige.com/wp-content/uploads/2025/02/Luzige-logox22ax333.png";

export const DEFAULT_MEASUREMENTS: Measurements = {
  Chest: 36, // in inches for US market
  Waist: 28,
  Hip: 38,
  Shoulder: 15.5,
  Sleeve: 23,
  Inseam: 31,
};

export const DEFAULT_FIT_PROFILE: FitProfile = {
  id: "profile-primary",
  label: "My Prom & Gala Profile",
  heightCm: 170, // 5'7"
  fitPreference: "Tailored",
  measurements: DEFAULT_MEASUREMENTS,
  analysis: null,
  updatedAt: "US Standard 2026 Profile",
};

export const HOUSE_ATELIER: AtelierProfile = {
  id: "luzige-couture",
  name: "Luzige Couture",
  location: "New York & Abuja · Shipping Nationwide Across the US",
  specialty: "Bespoke US Prom Gowns, Pageant, Bridal & Gala Haute Couture",
  rating: 4.98,
  completedCount: 620,
  turnaround: "3–4 weeks (Rush 14 days available)",
  surfaceTint: "#FBF7EE",
  startingPrice: "From $450",
  bio: "Luxury couture fashion house specializing in showstopping custom Prom gowns, sculpted corset mermaid silhouettes, floor-sweeping gala dresses, and red carpet bespoke creations for discerning US and international clients.",
};

export const STUDIO_FABRICS = [
  "Use Lookbook House Couture Fabric",
  "Heavy Stretch Mikado Silk",
  "Lustrous Silk Charmeuse & Chiffon",
  "Sparkly Beaded French Lace & Tulle",
  "Liquid Velvet with Stretch",
  "Illusion Mesh with Swarovski Elements",
  "Client Providing Custom Fabric",
];

export const FITTING_TIME_SLOTS = [
  "No appointment needed (measurements already scanned / submitted)",
  "Virtual Prom Consultation · Tomorrow 4:00 PM EST",
  "Virtual Prom Consultation · Saturday 1:00 PM EST",
  "Private Studio Fitting · New York / Abuja",
  "Rush Prom Fitting Consultation (Priority)",
];

export const OUTFITS: Outfit[] = [
  {
    id: "prom-royal-champagne",
    name: "Luzige Royal Prom Gown",
    category: "Prom",
    priceNaira: 650, // Storing USD value in numeric field
    priceLabel: "From $650",
    image: "https://luzige.com/wp-content/uploads/2025/02/cf6cd168-b006-4e4a-be36-6f263bcedbb5.jpg",
    surfaceTint: "#FBF7EE",
    aspectClass: "aspect-[3/4]",
    fabric: "Crystal-Embellished Tulle & Satin",
    leadTime: "3–4 weeks",
    minDays: 21,
    description:
      "A showstopping US Prom favorite: sculpted corseted bodice with shimmering crystal beadwork, thigh-high slit, and dramatic floor-sweeping train tailored to your exact height.",
  },
  {
    id: "sparkly-organza-trumpet",
    name: "Asymmetrical Sparkly Organza Evening Gown",
    category: "Evening",
    priceNaira: 580,
    priceLabel: "From $580",
    image: "https://luzige.com/wp-content/uploads/2025/02/241E2411-IVORY-1.webp",
    surfaceTint: "#FAF8FC",
    aspectClass: "aspect-[3/4]",
    fabric: "Sparkly Sleeveless Organza & Charmeuse",
    leadTime: "2–3 weeks",
    minDays: 14,
    description:
      "Modern asymmetrical trumpet gown featuring glistening organza fabric that captures every studio light, engineered for red carpets, galas, and prom royalty.",
  },
  {
    id: "mikado-gala-mauve",
    name: "Emerald & Mauve Stretch Mikado Gown",
    category: "Evening",
    priceNaira: 520,
    priceLabel: "From $520",
    image: "https://luzige.com/wp-content/uploads/2025/02/2112M5404-MAUVE-1-1-scaled-1.webp",
    surfaceTint: "#F6F3F9",
    aspectClass: "aspect-[3/4]",
    fabric: "Premium Stretch Mikado Silk",
    leadTime: "2–3 weeks",
    minDays: 14,
    description:
      "Timeless luxury silhouette featuring a sculpted neckline, tailored waist cinch, and fluid column skirt crafted in ultra-comfort Stretch Mikado.",
  },
  {
    id: "pageant-queen-gold",
    name: "Luzige Gold Pageant & Gala Robe",
    category: "Pageant",
    priceNaira: 890,
    priceLabel: "From $890",
    image: "https://luzige.com/wp-content/uploads/2025/02/Luzige_4396605-3ad3dx-4d9-normal.jpg",
    surfaceTint: "#FBF7EE",
    aspectClass: "aspect-[3/4]",
    fabric: "Gold Thread Embroidery & Chiffon",
    leadTime: "4 weeks",
    minDays: 28,
    description:
      "High-impact pageant dress with intricate metallic gold embroidery, sculpted sweetheart bodice, and dramatic flowing cape sleeves.",
  },
  {
    id: "couture-bridal-reception",
    name: "Haute Couture Bridal & Reception Gown",
    category: "Bridal",
    priceNaira: 1200,
    priceLabel: "From $1,200",
    image: "https://luzige.com/wp-content/uploads/2025/02/Luzige_4396605-3ad3-4d9-normal.png",
    surfaceTint: "#FAF9F5",
    aspectClass: "aspect-[3/4]",
    fabric: "Silk Crepe & Hand-Beaded French Pearls",
    leadTime: "4–6 weeks",
    minDays: 30,
    description:
      "Exclusive bespoke bridal gown featuring cathedral train options, hand-stitched pearl appliques, and a corset bodice calibrated to your exact posture.",
  },
  {
    id: "cocktail-luxe",
    name: "Sculpted Hourglass Cocktail Dress",
    category: "Cocktail",
    priceNaira: 390,
    priceLabel: "From $390",
    image: "https://luzige.com/wp-content/uploads/2025/02/Screenshot-2025-02-05-165511.jpg",
    surfaceTint: "#FDF5F7",
    aspectClass: "aspect-[3/4]",
    fabric: "Double-Weave Crepe",
    leadTime: "10–14 days",
    minDays: 10,
    description:
      "Chic, modern midi cocktail silhouette perfect for prom after-parties, semi-formals, and milestone celebrations.",
  },
];

export const HOW_IT_WORKS_STEPS = [
  {
    number: "01",
    title: "Dream or sketch your look",
    subtitle: "Select a gown from our US Prom collection, sketch on our canvas, or bring it to life in our AI Studio Gallery.",
  },
  {
    number: "02",
    title: "AI & custom measurement scan",
    subtitle: "Calibrate your front & side profile with AI Fit Studio or enter your tailored inches directly.",
  },
  {
    number: "03",
    title: "Customize likes & reference photos",
    subtitle: "Attach Pinterest inspo photos, color swatches, and likes/dislikes for our bespoke master tailors.",
  },
  {
    number: "04",
    title: "Track tailoring & US delivery",
    subtitle: "Receive studio cutting sheets, progress photos, and insured express delivery straight to your doorstep.",
  },
];

export const ORDER_JOURNEY_STAGES: { stage: any; description: string }[] = [
  { stage: "Design selected", description: "Your custom dress sketch, photos, and measurements are logged." },
  {
    stage: "Tailor confirmed",
    description: "Luzige Couture master tailor confirms fabric cut schedule and prom event timeline.",
  },
  { stage: "In production", description: "Your bespoke gown is hand-beaded, cut, and assembled." },
  {
    stage: "Ready for delivery",
    description: "Your couture gown has completed final quality check and is dispatched with tracking.",
  },
];
