import React, { useRef, useState, useEffect } from "react";
import { 
  Palette, 
  RotateCcw, 
  Trash2, 
  Download, 
  Check, 
  Sparkles, 
  Heart, 
  ThumbsDown, 
  Plus, 
  Image as ImageIcon,
  Layers,
  Sparkle
} from "lucide-react";
import { CustomPicture, CustomerPreferences } from "../types";

interface SketchAndNotesProps {
  initialSketch?: string;
  onSaveSketch: (dataUrl: string) => void;
  customPictures: CustomPicture[];
  onUpdatePictures: (pics: CustomPicture[]) => void;
  preferences: CustomerPreferences;
  onUpdatePreferences: (prefs: CustomerPreferences) => void;
}

const COLOR_PALETTE = [
  "#C1A765", // Luzige Gold
  "#000000", // Onyx
  "#7654E8", // Royal Violet
  "#D90429", // Crimson Red
  "#0F4C81", // Sapphire Blue
  "#0B6E4F", // Emerald Green
  "#E8C1C5", // Rose Blush
  "#FFFFFF", // Pure White
];

const POPULAR_LIKES = [
  "Corset Boning",
  "High Slit",
  "Mermaid Silhouette",
  "Sparkly Sequins / Crystals",
  "Off-The-Shoulder",
  "Dramatic Train",
  "Cowl Neckline",
  "Sheer Illusion Mesh",
  "Stretch Mikado Fabric",
  "Silk Charmeuse Drape",
  "Feather Accents",
  "Open Back",
];

const POPULAR_DISLIKES = [
  "No Itchy Lace",
  "No Puffy Sleeves",
  "No Deep Back",
  "No High Slit",
  "Avoid Stiff Fabrics",
  "No Heavy Trains",
  "No High Necklines",
  "Avoid Velvet",
];

export const SketchAndNotesSection: React.FC<SketchAndNotesProps> = ({
  initialSketch,
  onSaveSketch,
  customPictures,
  onUpdatePictures,
  preferences,
  onUpdatePreferences,
}) => {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);
  const [isDrawing, setIsDrawing] = useState(false);
  const [currentColor, setCurrentColor] = useState<string>("#C1A765");
  const [brushSize, setBrushSize] = useState<number>(3);
  const [isEraser, setIsEraser] = useState<boolean>(false);
  const [hasDrawn, setHasDrawn] = useState<boolean>(Boolean(initialSketch));
  const [newLike, setNewLike] = useState<string>("");
  const [newDislike, setNewDislike] = useState<string>("");
  const [activeCanvasBg, setActiveCanvasBg] = useState<"blank" | "gown" | "mermaid">("gown");

  // Canvas Initialization
  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext("2d");
    if (!ctx) return;

    // Set resolution
    const rect = canvas.getBoundingClientRect();
    canvas.width = rect.width * 2;
    canvas.height = 420 * 2;
    ctx.scale(2, 2);

    redrawBackground(ctx, rect.width, 420, activeCanvasBg, initialSketch);
  }, [activeCanvasBg]);

  const redrawBackground = (
    ctx: CanvasRenderingContext2D,
    width: number,
    height: number,
    bgType: "blank" | "gown" | "mermaid",
    customImgUrl?: string
  ) => {
    ctx.fillStyle = "#161618";
    ctx.fillRect(0, 0, width, height);

    // Draw grid subtle lines
    ctx.strokeStyle = "rgba(255, 255, 255, 0.05)";
    ctx.lineWidth = 1;
    for (let x = 0; x < width; x += 30) {
      ctx.beginPath();
      ctx.moveTo(x, 0);
      ctx.lineTo(x, height);
      ctx.stroke();
    }
    for (let y = 0; y < height; y += 30) {
      ctx.beginPath();
      ctx.moveTo(0, y);
      ctx.lineTo(width, y);
      ctx.stroke();
    }

    // Draw mannequin silhouettes if selected
    if (bgType !== "blank") {
      ctx.save();
      ctx.strokeStyle = "rgba(193, 167, 101, 0.28)";
      ctx.lineWidth = 1.5;
      ctx.setLineDash([4, 4]);

      const cx = width / 2;
      ctx.beginPath();
      // Head
      ctx.ellipse(cx, 45, 14, 18, 0, 0, Math.PI * 2);
      // Neck & Shoulders
      ctx.moveTo(cx - 6, 63);
      ctx.lineTo(cx - 38, 85);
      ctx.moveTo(cx + 6, 63);
      ctx.lineTo(cx + 38, 85);
      // Bust & Waist
      ctx.lineTo(cx + 26, 130);
      ctx.lineTo(cx + 16, 175); // waist
      ctx.lineTo(cx + 30, 220); // hips

      if (bgType === "mermaid") {
        ctx.lineTo(cx + 18, 280); // knee taper
        ctx.lineTo(cx + 55, 380); // flare
        ctx.lineTo(cx - 55, 380);
        ctx.lineTo(cx - 18, 280);
      } else {
        // A-line gown
        ctx.lineTo(cx + 70, 385);
        ctx.lineTo(cx - 70, 385);
      }

      ctx.lineTo(cx - 30, 220);
      ctx.lineTo(cx - 16, 175);
      ctx.lineTo(cx - 26, 130);
      ctx.lineTo(cx - 38, 85);
      ctx.stroke();
      ctx.restore();
    }

    if (customImgUrl) {
      const img = new Image();
      img.onload = () => {
        ctx.drawImage(img, 0, 0, width, height);
      };
      img.src = customImgUrl;
    }
  };

  const startDrawing = (e: React.MouseEvent<HTMLCanvasElement> | React.TouchEvent<HTMLCanvasElement>) => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext("2d");
    if (!ctx) return;

    setIsDrawing(true);
    setHasDrawn(true);
    const pos = getPos(e);
    ctx.beginPath();
    ctx.moveTo(pos.x, pos.y);
  };

  const draw = (e: React.MouseEvent<HTMLCanvasElement> | React.TouchEvent<HTMLCanvasElement>) => {
    if (!isDrawing) return;
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext("2d");
    if (!ctx) return;

    const pos = getPos(e);
    ctx.lineWidth = isEraser ? brushSize * 4 : brushSize;
    ctx.lineCap = "round";
    ctx.lineJoin = "round";
    ctx.strokeStyle = isEraser ? "#161618" : currentColor;

    ctx.lineTo(pos.x, pos.y);
    ctx.stroke();
  };

  const stopDrawing = () => {
    if (!isDrawing) return;
    setIsDrawing(false);
    const canvas = canvasRef.current;
    if (canvas) {
      onSaveSketch(canvas.toDataURL("image/png"));
    }
  };

  const getPos = (e: React.MouseEvent<HTMLCanvasElement> | React.TouchEvent<HTMLCanvasElement>) => {
    const canvas = canvasRef.current!;
    const rect = canvas.getBoundingClientRect();
    if ("touches" in e) {
      return {
        x: e.touches[0].clientX - rect.left,
        y: e.touches[0].clientY - rect.top,
      };
    }
    return {
      x: e.clientX - rect.left,
      y: e.clientY - rect.top,
    };
  };

  const handleClear = () => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext("2d");
    if (!ctx) return;
    const rect = canvas.getBoundingClientRect();
    redrawBackground(ctx, rect.width, 420, activeCanvasBg);
    setHasDrawn(false);
    onSaveSketch("");
  };

  // Custom Pictures handler
  const handlePhotoUpload = (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = e.target.files;
    if (!files || files.length === 0) return;

    Array.from(files).forEach((file) => {
      const reader = new FileReader();
      reader.onload = (uploadEvent) => {
        const url = uploadEvent.target?.result as string;
        if (url) {
          const newPic: CustomPicture = {
            id: `pic-${Date.now()}-${Math.random().toString(36).substr(2, 4)}`,
            url,
            note: file.name.replace(/\.[^/.]+$/, ""),
          };
          onUpdatePictures([...customPictures, newPic]);
        }
      };
      reader.readAsDataURL(file);
    });
  };

  const removePicture = (id: string) => {
    onUpdatePictures(customPictures.filter((p) => p.id !== id));
  };

  const updatePictureNote = (id: string, note: string) => {
    onUpdatePictures(
      customPictures.map((p) => (p.id === id ? { ...p, note } : p))
    );
  };

  // Preferences handlers
  const toggleLike = (tag: string) => {
    const exists = preferences.likes.includes(tag);
    const next = exists
      ? preferences.likes.filter((t) => t !== tag)
      : [...preferences.likes, tag];
    onUpdatePreferences({ ...preferences, likes: next });
  };

  const toggleDislike = (tag: string) => {
    const exists = preferences.dislikes.includes(tag);
    const next = exists
      ? preferences.dislikes.filter((t) => t !== tag)
      : [...preferences.dislikes, tag];
    onUpdatePreferences({ ...preferences, dislikes: next });
  };

  const addCustomLike = () => {
    if (!newLike.trim()) return;
    if (!preferences.likes.includes(newLike.trim())) {
      onUpdatePreferences({
        ...preferences,
        likes: [...preferences.likes, newLike.trim()],
      });
    }
    setNewLike("");
  };

  const addCustomDislike = () => {
    if (!newDislike.trim()) return;
    if (!preferences.dislikes.includes(newDislike.trim())) {
      onUpdatePreferences({
        ...preferences,
        dislikes: [...preferences.dislikes, newDislike.trim()],
      });
    }
    setNewDislike("");
  };

  return (
    <div className="space-y-10">
      {/* 1. Interactive Custom Sketchpad */}
      <section className="bg-[#19191C] text-white rounded-3xl p-6 sm:p-8 border border-white/10 shadow-2xl">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 pb-6 border-b border-white/10">
          <div>
            <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-[#C1A765]/20 text-[#C1A765] text-xs font-semibold tracking-wider uppercase mb-2">
              <Sparkles className="w-3.5 h-3.5" />
              Luzige Couture Design Studio
            </div>
            <h3 className="font-display text-2xl font-bold tracking-tight">
              Interactive Dress & Prom Sketchpad
            </h3>
            <p className="text-sm text-white/60 mt-1">
              Sketch your custom silhouette, train, neckline or corset directly on the canvas.
            </p>
          </div>

          <div className="flex items-center gap-2">
            <span className="text-xs text-white/50">Mannequin Guide:</span>
            <button
              type="button"
              onClick={() => setActiveCanvasBg("gown")}
              className={`px-3 py-1.5 rounded-lg text-xs font-medium transition-all ${
                activeCanvasBg === "gown"
                  ? "bg-[#C1A765] text-black font-semibold"
                  : "bg-white/10 hover:bg-white/15 text-white/80"
              }`}
            >
              A-Line
            </button>
            <button
              type="button"
              onClick={() => setActiveCanvasBg("mermaid")}
              className={`px-3 py-1.5 rounded-lg text-xs font-medium transition-all ${
                activeCanvasBg === "mermaid"
                  ? "bg-[#C1A765] text-black font-semibold"
                  : "bg-white/10 hover:bg-white/15 text-white/80"
              }`}
            >
              Mermaid
            </button>
            <button
              type="button"
              onClick={() => setActiveCanvasBg("blank")}
              className={`px-3 py-1.5 rounded-lg text-xs font-medium transition-all ${
                activeCanvasBg === "blank"
                  ? "bg-[#C1A765] text-black font-semibold"
                  : "bg-white/10 hover:bg-white/15 text-white/80"
              }`}
            >
              Blank
            </button>
          </div>
        </div>

        {/* Toolbar */}
        <div className="py-4 flex flex-wrap items-center justify-between gap-4 border-b border-white/10">
          <div className="flex items-center gap-2">
            <span className="text-xs text-white/50 font-medium mr-1">Color:</span>
            {COLOR_PALETTE.map((c) => (
              <button
                key={c}
                type="button"
                onClick={() => {
                  setCurrentColor(c);
                  setIsEraser(false);
                }}
                className={`w-7 h-7 rounded-full transition-transform border ${
                  currentColor === c && !isEraser
                    ? "scale-125 border-white ring-2 ring-[#C1A765]"
                    : "border-white/20 hover:scale-110"
                }`}
                style={{ backgroundColor: c }}
                title={c}
              />
            ))}
          </div>

          <div className="flex items-center gap-3">
            <label className="text-xs text-white/60 flex items-center gap-2">
              Size:
              <input
                type="range"
                min="1"
                max="12"
                value={brushSize}
                onChange={(e) => setBrushSize(Number(e.target.value))}
                className="w-20 accent-[#C1A765]"
              />
            </label>

            <button
              type="button"
              onClick={() => setIsEraser(!isEraser)}
              className={`px-3 py-1.5 rounded-lg text-xs font-semibold flex items-center gap-1.5 transition-colors ${
                isEraser
                  ? "bg-red-500/20 text-red-400 border border-red-500/30"
                  : "bg-white/10 hover:bg-white/20 text-white"
              }`}
            >
              Eraser
            </button>

            <button
              type="button"
              onClick={handleClear}
              className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-white/10 hover:bg-red-500/20 hover:text-red-300 text-white flex items-center gap-1.5 transition-colors"
            >
              <Trash2 className="w-3.5 h-3.5" />
              Clear
            </button>
          </div>
        </div>

        {/* Canvas Area */}
        <div className="relative mt-4 rounded-2xl overflow-hidden border border-white/15 bg-[#161618]">
          <canvas
            ref={canvasRef}
            onMouseDown={startDrawing}
            onMouseMove={draw}
            onMouseUp={stopDrawing}
            onMouseLeave={stopDrawing}
            onTouchStart={startDrawing}
            onTouchMove={draw}
            onTouchEnd={stopDrawing}
            className="w-full h-[420px] cursor-crosshair touch-none"
          />

          {!hasDrawn && (
            <div className="absolute inset-0 pointer-events-none flex flex-col items-center justify-center text-center p-6 bg-black/20 backdrop-blur-[1px]">
              <Palette className="w-10 h-10 text-[#C1A765]/80 mb-2 animate-pulse" />
              <p className="text-sm font-semibold text-white">Start Drawing Your Dress</p>
              <p className="text-xs text-white/60 max-w-sm mt-0.5">
                Use your finger or mouse to draw custom necklines, train lengths, cape details, or cutouts.
              </p>
            </div>
          )}
        </div>

        <div className="mt-3 flex items-center justify-between text-xs text-white/50">
          <span>✓ Saved automatically with your bespoke order.</span>
          <span>US Prom & Gala 2026 Ready</span>
        </div>
      </section>

      {/* 2. Customer Likes & Dislikes / Style Notes */}
      <section className="bg-white rounded-3xl p-6 sm:p-8 border border-[#211D2B]/10 shadow-sm text-[#211D2B]">
        <div className="pb-6 border-b border-[#211D2B]/8">
          <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-[#7654E8]/10 text-[#7654E8] text-xs font-semibold tracking-wider uppercase mb-2">
            <Heart className="w-3.5 h-3.5" />
            Personal Fit & Style Dossier
          </div>
          <h3 className="font-display text-2xl font-bold tracking-tight text-[#211D2B]">
            What You Love & What You Dislike
          </h3>
          <p className="text-sm text-[#6E687B] mt-1">
            Ensure our master tailors craft your gown to your exact comfort and aesthetic standards.
          </p>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 gap-8 mt-6">
          {/* Likes Column */}
          <div className="bg-[#FAF8FC] p-5 rounded-2xl border border-[#7654E8]/15">
            <div className="flex items-center gap-2 text-[#7654E8] font-bold text-sm mb-3">
              <Heart className="w-4 h-4 fill-current" />
              <span>Features I Love (Click to toggle)</span>
            </div>
            <div className="flex flex-wrap gap-2 mb-4">
              {POPULAR_LIKES.map((tag) => {
                const active = preferences.likes.includes(tag);
                return (
                  <button
                    key={tag}
                    type="button"
                    onClick={() => toggleLike(tag)}
                    className={`px-3 py-1.5 rounded-full text-xs font-medium transition-all ${
                      active
                        ? "bg-[#7654E8] text-white shadow-sm font-semibold scale-105"
                        : "bg-white text-[#6E687B] border border-[#211D2B]/10 hover:border-[#7654E8]"
                    }`}
                  >
                    {active ? "✓ " : "+ "}
                    {tag}
                  </button>
                );
              })}
            </div>

            <div className="flex items-center gap-2">
              <input
                type="text"
                placeholder="Add custom detail (e.g. Ruched waist)..."
                value={newLike}
                onChange={(e) => setNewLike(e.target.value)}
                onKeyDown={(e) => e.key === "Enter" && addCustomLike()}
                className="flex-1 px-3 py-2 text-xs rounded-xl border border-[#211D2B]/15 bg-white focus:outline-none focus:ring-1 focus:ring-[#7654E8]"
              />
              <button
                type="button"
                onClick={addCustomLike}
                className="px-3 py-2 bg-[#7654E8] text-white rounded-xl text-xs font-semibold hover:bg-[#6442D6]"
              >
                Add
              </button>
            </div>
          </div>

          {/* Dislikes Column */}
          <div className="bg-[#FFF5F5] p-5 rounded-2xl border border-red-200">
            <div className="flex items-center gap-2 text-red-600 font-bold text-sm mb-3">
              <ThumbsDown className="w-4 h-4 fill-current" />
              <span>Hard No's & Dislikes (Avoid these)</span>
            </div>
            <div className="flex flex-wrap gap-2 mb-4">
              {POPULAR_DISLIKES.map((tag) => {
                const active = preferences.dislikes.includes(tag);
                return (
                  <button
                    key={tag}
                    type="button"
                    onClick={() => toggleDislike(tag)}
                    className={`px-3 py-1.5 rounded-full text-xs font-medium transition-all ${
                      active
                        ? "bg-red-600 text-white shadow-sm font-semibold scale-105"
                        : "bg-white text-[#6E687B] border border-red-200 hover:border-red-400"
                    }`}
                  >
                    {active ? "✕ " : "+ "}
                    {tag}
                  </button>
                );
              })}
            </div>

            <div className="flex items-center gap-2">
              <input
                type="text"
                placeholder="Add dislike (e.g. No see-through mesh)..."
                value={newDislike}
                onChange={(e) => setNewDislike(e.target.value)}
                onKeyDown={(e) => e.key === "Enter" && addCustomDislike()}
                className="flex-1 px-3 py-2 text-xs rounded-xl border border-red-200 bg-white focus:outline-none focus:ring-1 focus:ring-red-500"
              />
              <button
                type="button"
                onClick={addCustomDislike}
                className="px-3 py-2 bg-red-600 text-white rounded-xl text-xs font-semibold hover:bg-red-700"
              >
                Add
              </button>
            </div>
          </div>
        </div>

        {/* Detailed notes */}
        <div className="mt-6">
          <label className="block text-xs font-bold text-[#211D2B] uppercase tracking-wider mb-2">
            Additional Custom Fit & Style Notes
          </label>
          <textarea
            rows={3}
            value={preferences.notes || ""}
            onChange={(e) =>
              onUpdatePreferences({ ...preferences, notes: e.target.value })
            }
            placeholder="Tell us about your event theme, heels height (inches), target Prom date, or specific comfort needs..."
            className="w-full p-3.5 text-sm rounded-2xl border border-[#211D2B]/15 bg-[#FAF8FC] focus:outline-none focus:ring-2 focus:ring-[#C1A765]"
          />
        </div>
      </section>

      {/* 3. Custom Inspo Pictures Upload */}
      <section className="bg-white rounded-3xl p-6 sm:p-8 border border-[#211D2B]/10 shadow-sm text-[#211D2B]">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 pb-6 border-b border-[#211D2B]/8">
          <div>
            <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-[#C1A765]/20 text-[#8B7332] text-xs font-semibold tracking-wider uppercase mb-2">
              <ImageIcon className="w-3.5 h-3.5" />
              Customer Moodboard
            </div>
            <h3 className="font-display text-2xl font-bold tracking-tight text-[#211D2B]">
              Upload Your Custom Photos & Inspo
            </h3>
            <p className="text-sm text-[#6E687B] mt-1">
              Send Pinterest pictures, celebrity dress screenshots, back-view angles, or fabric close-ups.
            </p>
          </div>

          <label className="cursor-pointer px-5 py-2.5 rounded-xl bg-[#211D2B] hover:bg-[#C1A765] hover:text-black text-white text-xs font-semibold transition-all inline-flex items-center gap-2 shrink-0">
            <Plus className="w-4 h-4" />
            <span>Upload Reference Photos</span>
            <input
              type="file"
              multiple
              accept="image/*"
              onChange={handlePhotoUpload}
              className="hidden"
            />
          </label>
        </div>

        {customPictures.length === 0 ? (
          <div className="mt-6 border-2 border-dashed border-[#211D2B]/15 rounded-2xl p-8 text-center bg-[#FAF8FC]">
            <ImageIcon className="w-10 h-10 text-[#C1A765] mx-auto mb-2 opacity-60" />
            <p className="text-sm font-semibold text-[#211D2B]">No custom pictures attached yet</p>
            <p className="text-xs text-[#6E687B] mt-1 max-w-sm mx-auto">
              Add multiple screenshots from Instagram, TikTok, or red carpet events to help our couture designers craft your dream Prom gown.
            </p>
          </div>
        ) : (
          <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-4 mt-6">
            {customPictures.map((pic) => (
              <div
                key={pic.id}
                className="relative rounded-2xl overflow-hidden border border-[#211D2B]/10 bg-[#FAF8FC] group shadow-sm flex flex-col"
              >
                <div className="h-48 w-full bg-black/5 relative overflow-hidden">
                  <img
                    src={pic.url}
                    alt={pic.note || "Inspo photo"}
                    className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300"
                  />
                  <button
                    type="button"
                    onClick={() => removePicture(pic.id)}
                    className="absolute top-2 right-2 p-1.5 rounded-full bg-black/60 text-white hover:bg-red-600 transition-colors"
                    title="Remove picture"
                  >
                    <Trash2 className="w-3.5 h-3.5" />
                  </button>
                </div>
                <div className="p-3 bg-white flex-1">
                  <input
                    type="text"
                    value={pic.note || ""}
                    onChange={(e) => updatePictureNote(pic.id, e.target.value)}
                    placeholder="Note: e.g. Love this neckline"
                    className="w-full text-xs px-2.5 py-1.5 rounded-lg border border-[#211D2B]/15 focus:outline-none focus:ring-1 focus:ring-[#C1A765]"
                  />
                </div>
              </div>
            ))}
          </div>
        )}
      </section>
    </div>
  );
};
