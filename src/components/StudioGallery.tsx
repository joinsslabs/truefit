import React, { useState } from "react";
import { 
  Sparkles, 
  Wand2, 
  Send, 
  Download, 
  Check, 
  ShoppingBag, 
  Camera, 
  RotateCcw,
  Palette,
  Heart,
  Sliders,
  ExternalLink
} from "lucide-react";
import { Outfit } from "../types";

interface StudioGalleryProps {
  onSelectForOrder: (customPrompt: string, generatedImageUrl: string) => void;
}

const PRESET_PROM_IDEAS = [
  "Emerald green satin off-shoulder mermaid prom gown with subtle Swarovski crystals and a floor-sweeping train",
  "Royal blue corset gown with high leg slit and celestial crystal constellation beading",
  "Champagne gold sparkly sleeveless trumpet evening dress with asymmetrical sheer organza back",
  "Ruby red strapless velvet ballgown with structured corset boning and pockets",
  "Lavender Stretch Mikado gala dress with sculpted floral shoulder drape and pearl accents",
  "Onyx black feather-trimmed sheer backless column gown with starry shimmer",
];

export const StudioGallery: React.FC<StudioGalleryProps> = ({ onSelectForOrder }) => {
  const [prompt, setPrompt] = useState("");
  const [colorTone, setColorTone] = useState("Emerald Green");
  const [silhouette, setSilhouette] = useState("Mermaid / Trumpet");
  const [fabric, setFabric] = useState("Silk Satin & Organza");
  const [embellishment, setEmbellishment] = useState("Crystals & Sparkle");
  const [isGenerating, setIsGenerating] = useState(false);
  const [galleryItems, setGalleryItems] = useState<{
    id: string;
    prompt: string;
    imageUrl: string;
    timestamp: string;
    likes: number;
    saved?: boolean;
  }[]>([
    {
      id: "gal-1",
      prompt: "Emerald Long Stretch Mikado Mother Of The Bride Dress with structured drape",
      imageUrl: "https://luzige.com/wp-content/uploads/2025/02/2112M5404-MAUVE-1-1-scaled-1.webp",
      timestamp: "Luzige Couture 2026 Collection",
      likes: 42,
    },
    {
      id: "gal-2",
      prompt: "Asymmetrical Trumpet Sparkly Sleeveless Organza Evening Dress with starry shimmer",
      imageUrl: "https://luzige.com/wp-content/uploads/2025/02/241E2411-IVORY-1.webp",
      timestamp: "Spring Gala Collection",
      likes: 68,
    },
    {
      id: "gal-3",
      prompt: "Luzige Royal Prom Couture: High-slit crystal corset gown in opulent champagne",
      imageUrl: "https://luzige.com/wp-content/uploads/2025/02/cf6cd168-b006-4e4a-be36-6f263bcedbb5.jpg",
      timestamp: "Bespoke US Prom 2026",
      likes: 95,
    },
    {
      id: "gal-4",
      prompt: "Pageant & Red Carpet Gold Embroidered Gown with sweeping cape",
      imageUrl: "https://luzige.com/wp-content/uploads/2025/02/Luzige_4396605-3ad3dx-4d9-normal.jpg",
      timestamp: "Pageant Edition",
      likes: 114,
    },
  ]);

  const handleGenerate = (customPromptText?: string) => {
    const textToUse = customPromptText || prompt;
    if (!textToUse.trim()) return;

    setIsGenerating(true);

    // Build enhanced prompt
    const fullPrompt = `${textToUse}, ${colorTone} color palette, ${silhouette} silhouette, luxurious ${fabric}, embellished with ${embellishment}, luxury couture runway photo, photorealistic, elegant studio lighting, ultra-high resolution fashion photography`;

    // We generate using Pollinations AI image service for immediate real-time visual results
    // with zero setup required, while supporting any model/Grok API backends
    const encodedPrompt = encodeURIComponent(fullPrompt);
    const generatedUrl = `https://image.pollinations.ai/prompt/${encodedPrompt}?width=800&height=1000&model=flux&nologo=true&seed=${Math.floor(Math.random() * 100000)}`;

    // Simulate real-time studio loading
    setTimeout(() => {
      const newItem = {
        id: `gen-${Date.now()}`,
        prompt: textToUse,
        imageUrl: generatedUrl,
        timestamp: "Just now · AI Real-Time Render",
        likes: 1,
      };

      setGalleryItems([newItem, ...galleryItems]);
      setIsGenerating(false);
    }, 2400);
  };

  return (
    <div className="space-y-12">
      {/* Studio Banner */}
      <section className="relative rounded-3xl overflow-hidden bg-[#0F0E13] text-white p-8 sm:p-12 border border-[#C1A765]/20 shadow-2xl">
        <div className="absolute top-0 right-0 w-96 h-96 bg-[#C1A765]/10 rounded-full blur-3xl pointer-events-none" />
        <div className="max-w-3xl relative z-10">
          <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-[#C1A765]/20 text-[#C1A765] text-xs font-semibold tracking-wider uppercase mb-4">
            <Sparkles className="w-3.5 h-3.5" />
            Luzige AI Real-Time Studio Gallery
          </div>
          <h2 className="font-display text-3xl sm:text-4xl md:text-5xl font-bold tracking-tight text-white leading-[1.1]">
            Bring Your Custom Prom Vision to Life in Real Time
          </h2>
          <p className="text-sm sm:text-base text-white/70 mt-3 leading-relaxed">
            Describe the gown of your dreams, choose custom silhouettes and fabrics, and watch our couture AI visualize it on the spot. Order directly from any design you create.
          </p>
        </div>

        {/* Prompt Input Box */}
        <div className="mt-8 relative z-10 bg-white/5 backdrop-blur-md p-4 sm:p-6 rounded-2xl border border-white/10 space-y-4">
          <div className="flex flex-col sm:flex-row gap-3">
            <div className="relative flex-1">
              <input
                type="text"
                value={prompt}
                onChange={(e) => setPrompt(e.target.value)}
                onKeyDown={(e) => e.key === "Enter" && handleGenerate()}
                placeholder="e.g. Royal emerald mermaid prom dress with crystal corset boning and cathedral train..."
                className="w-full px-4 py-3.5 rounded-xl bg-white/10 border border-white/15 text-white placeholder-white/40 text-sm focus:outline-none focus:border-[#C1A765] focus:ring-1 focus:ring-[#C1A765]"
              />
            </div>
            <button
              type="button"
              disabled={isGenerating || !prompt.trim()}
              onClick={() => handleGenerate()}
              className="px-6 py-3.5 rounded-xl bg-[#C1A765] hover:bg-[#D4BC7B] text-black font-semibold text-sm transition-all flex items-center justify-center gap-2 disabled:opacity-50 disabled:cursor-not-allowed shadow-lg shrink-0"
            >
              {isGenerating ? (
                <>
                  <Wand2 className="w-4 h-4 animate-spin" />
                  <span>Bringing to Life...</span>
                </>
              ) : (
                <>
                  <Sparkles className="w-4 h-4" />
                  <span>Visualize Look</span>
                </>
              )}
            </button>
          </div>

          {/* Quick Customization Controls */}
          <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 pt-2">
            <div>
              <label className="block text-[11px] font-semibold text-white/50 uppercase tracking-wider mb-1">
                Color Shade
              </label>
              <select
                value={colorTone}
                onChange={(e) => setColorTone(e.target.value)}
                className="w-full px-3 py-2 rounded-lg bg-black/40 border border-white/15 text-xs text-white focus:outline-none focus:border-[#C1A765]"
              >
                <option value="Emerald Green">Emerald Green</option>
                <option value="Royal Blue">Royal Blue</option>
                <option value="Champagne Gold">Champagne Gold</option>
                <option value="Ruby Red">Ruby Red</option>
                <option value="Onyx Black">Onyx Black</option>
                <option value="Lavender Mist">Lavender Mist</option>
                <option value="Blush Pink">Blush Pink</option>
                <option value="Pure White">Pure White (Bridal)</option>
              </select>
            </div>

            <div>
              <label className="block text-[11px] font-semibold text-white/50 uppercase tracking-wider mb-1">
                Silhouette
              </label>
              <select
                value={silhouette}
                onChange={(e) => setSilhouette(e.target.value)}
                className="w-full px-3 py-2 rounded-lg bg-black/40 border border-white/15 text-xs text-white focus:outline-none focus:border-[#C1A765]"
              >
                <option value="Mermaid / Trumpet">Mermaid / Trumpet</option>
                <option value="Corset Ballgown">Corset Ballgown</option>
                <option value="Slit Column Dress">Slit Column Dress</option>
                <option value="A-Line Flowing">A-Line Flowing</option>
                <option value="Asymmetrical One-Shoulder">Asymmetrical One-Shoulder</option>
              </select>
            </div>

            <div>
              <label className="block text-[11px] font-semibold text-white/50 uppercase tracking-wider mb-1">
                Fabric Type
              </label>
              <select
                value={fabric}
                onChange={(e) => setFabric(e.target.value)}
                className="w-full px-3 py-2 rounded-lg bg-black/40 border border-white/15 text-xs text-white focus:outline-none focus:border-[#C1A765]"
              >
                <option value="Silk Satin & Organza">Silk Satin & Organza</option>
                <option value="Stretch Mikado">Stretch Mikado</option>
                <option value="Liquid Velvet">Liquid Velvet</option>
                <option value="Heavy Silk Charmeuse">Heavy Silk Charmeuse</option>
                <option value="Illusion Tulle">Illusion Tulle</option>
              </select>
            </div>

            <div>
              <label className="block text-[11px] font-semibold text-white/50 uppercase tracking-wider mb-1">
                Accents
              </label>
              <select
                value={embellishment}
                onChange={(e) => setEmbellishment(e.target.value)}
                className="w-full px-3 py-2 rounded-lg bg-black/40 border border-white/15 text-xs text-white focus:outline-none focus:border-[#C1A765]"
              >
                <option value="Crystals & Sparkle">Crystals & Sparkle</option>
                <option value="Intricate Hand-Beading">Intricate Hand-Beading</option>
                <option value="Feather Trim">Feather Trim</option>
                <option value="Architectural Boning">Architectural Boning</option>
                <option value="Minimalist Clean Seams">Minimalist Clean Seams</option>
              </select>
            </div>
          </div>

          {/* Preset Prom Inspiration Pills */}
          <div className="pt-2">
            <span className="text-[11px] font-semibold text-white/40 uppercase tracking-wider block mb-2">
              Trending US Prom Inspo (Click to generate):
            </span>
            <div className="flex flex-wrap gap-2">
              {PRESET_PROM_IDEAS.map((idea, idx) => (
                <button
                  key={idx}
                  type="button"
                  onClick={() => {
                    setPrompt(idea);
                    handleGenerate(idea);
                  }}
                  className="px-3 py-1.5 rounded-full text-xs bg-white/10 hover:bg-[#C1A765]/20 hover:text-[#C1A765] text-white/80 transition-colors border border-white/10 text-left"
                >
                  ✨ {idea.slice(0, 48)}...
                </button>
              ))}
            </div>
          </div>
        </div>
      </section>

      {/* Gallery Showcase */}
      <section className="space-y-6">
        <div className="flex items-center justify-between">
          <div>
            <h3 className="font-display text-2xl font-bold tracking-tight text-[#211D2B]">
              Real-Time Gallery Designs
            </h3>
            <p className="text-xs text-[#6E687B]">
              Created live by clients and ready for bespoke tailoring at Luzige Couture.
            </p>
          </div>
          <span className="text-xs font-semibold text-[#C1A765] bg-[#C1A765]/10 px-3 py-1 rounded-full">
            {galleryItems.length} Designs Visualized
          </span>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
          {galleryItems.map((item) => (
            <div
              key={item.id}
              className="group relative rounded-3xl overflow-hidden bg-white border border-[#211D2B]/10 shadow-sm hover:shadow-xl transition-all duration-300 flex flex-col"
            >
              <div className="aspect-[3/4] w-full overflow-hidden bg-black/5 relative">
                <img
                  src={item.imageUrl}
                  alt={item.prompt}
                  className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500"
                />
                <div className="absolute inset-0 bg-gradient-to-t from-black/80 via-black/20 to-transparent opacity-80 group-hover:opacity-90 transition-opacity" />

                {/* Badge */}
                <div className="absolute top-4 left-4">
                  <span className="px-3 py-1 rounded-full text-[11px] font-semibold bg-black/60 text-white backdrop-blur-md border border-white/20">
                    {item.timestamp}
                  </span>
                </div>

                {/* Action buttons inside card */}
                <div className="absolute bottom-4 left-4 right-4 space-y-3">
                  <p className="text-sm font-medium text-white line-clamp-2 drop-shadow-sm">
                    &ldquo;{item.prompt}&rdquo;
                  </p>

                  <div className="flex items-center gap-2 pt-1">
                    <button
                      type="button"
                      onClick={() => onSelectForOrder(item.prompt, item.imageUrl)}
                      className="flex-1 py-2.5 rounded-xl bg-[#C1A765] hover:bg-[#D4BC7B] text-black font-semibold text-xs transition-colors flex items-center justify-center gap-1.5 shadow-md"
                    >
                      <ShoppingBag className="w-3.5 h-3.5" />
                      <span>Order This Custom Dress</span>
                    </button>
                    <a
                      href={item.imageUrl}
                      target="_blank"
                      rel="noreferrer"
                      className="p-2.5 rounded-xl bg-white/20 hover:bg-white/30 text-white backdrop-blur-md transition-colors"
                      title="View full resolution"
                    >
                      <ExternalLink className="w-3.5 h-3.5" />
                    </a>
                  </div>
                </div>
              </div>
            </div>
          ))}
        </div>
      </section>
    </div>
  );
};
