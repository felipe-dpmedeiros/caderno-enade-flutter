import {
  useCurrentFrame,
  interpolate,
  Easing,
  Interactive,
  AbsoluteFill,
} from "remotion";
import { staticFile } from "remotion";
import {
  colors,
  entrance,
  slamIn,
  sceneWindowMotion,
  Kicker,
  PhoneFrame,
  SlideNumber,
} from "../shared";

const OVERSHOOT = Easing.bezier(0.22, 1.35, 0.36, 1);

export const ProductScene = ({ start, end }: { start: number; end: number }) => {
  const frame = useCurrentFrame();
  const motion = sceneWindowMotion(frame, start, end);
  const local = frame - start;

  return (
    <AbsoluteFill
      name="Scene - Product"
      style={{ opacity: motion.opacity, scale: motion.scale }}
    >
      <div style={{ position: "absolute", inset: 0, display: "flex", justifyContent: "center", alignItems: "center", padding: "0 130px", gap: 86 }}>
        {/* left column */}
        <div style={{ flex: "0 0 920px", display: "flex", flexDirection: "column", gap: 22, alignItems: "flex-start" }}>
          <Kicker delay={8} localFrame={local}>
            O PRODUTO
          </Kicker>

          <Interactive.Div
            name="ProductHeadline"
            style={{
              ...slamIn(local, 16, 26, 34),
              fontFamily: "'Lora', Georgia, serif",
              color: colors.cream,
              fontSize: 92,
              fontWeight: 700,
              letterSpacing: "-0.02em",
              lineHeight: 0.96,
            }}
          >
            Caderno Enade
          </Interactive.Div>

          <Interactive.Div
            name="ProductSub"
            style={{
              ...entrance(local, 30, 26),
              fontFamily: "'Lora', Georgia, serif",
              color: colors.creamDim,
              fontSize: 29,
              lineHeight: 1.34,
              maxWidth: 640,
            }}
          >
            Um simulado de provas — cartão-resposta, rascunho por questão e histórico — feito com Flutter multiplataforma.
          </Interactive.Div>

          <div style={{ display: "flex", gap: 14 }}>
            {["Flutter", "Android", "45 questões"].map((tag, i) => {
              const pop = slamIn(local, 36 + i * 9, 20, 14, 0.55);
              return (
                <div
                  key={tag}
                  style={{
                    ...pop,
                    fontFamily: "'Segoe UI', Arial, sans-serif",
                    fontWeight: 700,
                    fontSize: 15,
                    letterSpacing: "0.18em",
                    color: colors.gold,
                    border: "2px solid rgba(217,176,85,0.55)",
                    borderRadius: 999,
                    padding: "10px 20px",
                    textTransform: "uppercase",
                    whiteSpace: "nowrap",
                    background: "rgba(217,176,85,0.08)",
                  }}
                >
                  {tag}
                </div>
              );
            })}
          </div>

          <div style={{ ...entrance(local, 52, 28), display: "flex", alignItems: "center", gap: 18, marginTop: 16 }}>
            <div style={{ width: 54, height: 4, background: colors.gold, borderRadius: 2, boxShadow: "0 0 14px rgba(217,176,85,0.6)" }} />
            <Interactive.Div
              name="ProductNote"
              style={{
                fontFamily: "'Lora', Georgia, serif",
                fontStyle: "italic",
                color: colors.creamFaint,
                fontSize: 21,
              }}
            >
              feito à mão, questão por questão
            </Interactive.Div>
          </div>
        </div>

        {/* right: phone slides in with 3D turn */}
        <Interactive.Div
          name="Phone"
          style={{
            opacity: interpolate(local, [18, 58], [0, 1], {
              extrapolateRight: "clamp",
              extrapolateLeft: "clamp",
              easing: Easing.bezier(0.16, 1, 0.3, 1),
            }),
            transform: `perspective(1600px) rotateY(${interpolate(local, [18, 58], [-22, 0], {
              extrapolateRight: "clamp",
              extrapolateLeft: "clamp",
              easing: OVERSHOOT,
            })}deg) translateX(${interpolate(local, [18, 58], [240, 0], {
              extrapolateRight: "clamp",
              extrapolateLeft: "clamp",
              easing: OVERSHOOT,
            })}px) scale(${interpolate(local, [18, 58], [0.72, 1], {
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
          <PhoneFrame src={staticFile("home.png")} width={350} angle={-7} />
        </Interactive.Div>
      </div>

      <SlideNumber index={2} total={6} localFrame={local} />
    </AbsoluteFill>
  );
};
