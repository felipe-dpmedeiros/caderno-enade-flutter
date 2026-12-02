import {
  useCurrentFrame,
  interpolate,
  Easing,
  Interactive,
  AbsoluteFill,
} from "remotion";
import { AnimatedImage, staticFile } from "remotion";
import {
  colors,
  slamIn,
  sceneWindowMotion,
  Kicker,
  SlideNumber,
} from "../shared";

const OVERSHOOT = Easing.bezier(0.22, 1.35, 0.36, 1);

const features: [string, string][] = [
  ["10 questões sorteadas", "de um banco de 45, por tentativa"],
  ["Cartão-resposta à parte", "marcações independentes da resposta"],
  ["Rascunho por questão", "anotado e guardado automaticamente"],
  ["Histórico de desempenho", "nota, gráfico e temas a reforçar"],
];

export const DetailScene = ({ start, end }: { start: number; end: number }) => {
  const frame = useCurrentFrame();
  const motion = sceneWindowMotion(frame, start, end);
  const local = frame - start;

  return (
    <AbsoluteFill
      name="Scene - Detail"
      style={{ opacity: motion.opacity, scale: motion.scale }}
    >
      <div style={{ position: "absolute", inset: 0, display: "flex", justifyContent: "center", alignItems: "center", padding: "0 130px", gap: 100 }}>
        {/* left column */}
        <div style={{ flex: "0 0 880px", display: "flex", flexDirection: "column", gap: 20, alignItems: "flex-start" }}>
          <Kicker delay={8} localFrame={local}>
            COMO ELE FUNCIONA
          </Kicker>

          <Interactive.Div
            name="DetailHeadline"
            style={{
              ...slamIn(local, 16, 26, 32),
              fontFamily: "'Lora', Georgia, serif",
              color: colors.cream,
              fontSize: 82,
              fontWeight: 700,
              letterSpacing: "-0.02em",
              lineHeight: 0.98,
            }}
          >
            Sua prova,
            <br />
            na sua mão.
          </Interactive.Div>

          <div style={{ display: "flex", flexDirection: "column", gap: 18, marginTop: 14 }}>
            {features.map(([title, detail], i) => (
              <Interactive.Div
                key={title}
                name={`Feature-${i}`}
                style={{
                  ...slamIn(local, 38 + i * 10, 22, 26, 0.9),
                  display: "flex",
                  gap: 18,
                  alignItems: "center",
                }}
              >
                <div
                  style={{
                    width: 44,
                    height: 44,
                    borderRadius: "50%",
                    border: "3px solid rgba(217,176,85,0.8)",
                    background: "rgba(217,176,85,0.10)",
                    boxShadow: "0 0 18px rgba(217,176,85,0.22)",
                    display: "flex",
                    alignItems: "center",
                    justifyContent: "center",
                    color: colors.gold,
                    fontFamily: "'Segoe UI', Arial, sans-serif",
                    fontWeight: 800,
                    fontSize: 22,
                    flexShrink: 0,
                  }}
                >
                  ✓
                </div>
                <div style={{ display: "flex", flexDirection: "column", gap: 2 }}>
                  <Interactive.Div style={{ fontFamily: "'Lora', Georgia, serif", color: colors.cream, fontSize: 26, fontWeight: 700, letterSpacing: "-0.01em", lineHeight: 1.12 }}>
                    {title}
                  </Interactive.Div>
                  <Interactive.Div style={{ fontFamily: "'Lora', Georgia, serif", fontStyle: "italic", color: colors.creamDim, fontSize: 19, lineHeight: 1.2 }}>
                    {detail}
                  </Interactive.Div>
                </div>
              </Interactive.Div>
            ))}
          </div>
        </div>

        {/* right: phone with animated GIF */}
        <Interactive.Div
          name="GifPhone"
          style={{
            opacity: interpolate(local, [30, 56], [0, 1], {
              extrapolateRight: "clamp",
              extrapolateLeft: "clamp",
              easing: Easing.bezier(0.16, 1, 0.3, 1),
            }),
            transform: `perspective(1500px) rotateY(${interpolate(local, [30, 56], [18, 0], {
              extrapolateRight: "clamp",
              extrapolateLeft: "clamp",
              easing: OVERSHOOT,
            })}deg) translateX(${interpolate(local, [30, 56], [200, 0], {
              extrapolateRight: "clamp",
              extrapolateLeft: "clamp",
              easing: OVERSHOOT,
            })}px) scale(${interpolate(local, [30, 56], [0.78, 1], {
              extrapolateRight: "clamp",
              extrapolateLeft: "clamp",
              easing: OVERSHOOT,
            })})`,
            display: "flex",
            alignItems: "center",
            justifyContent: "center",
            transformStyle: "preserve-3d",
          }}
        >
          <div
            style={{
              width: 300,
              aspectRatio: "1080 / 2400",
              borderRadius: 34,
              background: "#0C0605",
              padding: 14,
              border: "2px solid rgba(217,176,85,0.55)",
              boxShadow: "0 50px 90px rgba(0,0,0,0.75), 0 0 0 1px rgba(255,255,255,0.04)",
              overflow: "hidden",
              position: "relative",
            }}
          >
            <div style={{ width: "100%", height: "100%", borderRadius: 26, overflow: "hidden", background: "#0C0605", display: "flex", justifyContent: "center" }}>
              <AnimatedImage src={staticFile("flow.gif")} width={272} height={610} loopBehavior="loop" style={{ objectFit: "cover" }} />
            </div>
            <div style={{ position: "absolute", inset: 0, borderRadius: 34, background: "linear-gradient(140deg, rgba(255,255,255,0.10) 0%, rgba(255,255,255,0) 30%)", pointerEvents: "none" }} />
          </div>
        </Interactive.Div>
      </div>

      <SlideNumber index={3} total={6} localFrame={local} />
    </AbsoluteFill>
  );
};
