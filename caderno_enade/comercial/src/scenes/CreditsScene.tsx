import {
  useCurrentFrame,
  interpolate,
  Easing,
  Interactive,
  AbsoluteFill,
} from "remotion";
import { Img, staticFile } from "remotion";
import {
  colors,
  slamIn,
  sceneWindowMotion,
  Kicker,
  SlideNumber,
} from "../shared";

const OVERSHOOT = Easing.bezier(0.22, 1.35, 0.36, 1);

export const CreditsScene = ({ start, end }: { start: number; end: number }) => {
  const frame = useCurrentFrame();
  const motion = sceneWindowMotion(frame, start, end);
  const local = frame - start;

  return (
    <AbsoluteFill
      name="Scene - Credits"
      style={{ opacity: motion.opacity, scale: motion.scale }}
    >
      {/* watermark */}
      <div
        style={{
          position: "absolute",
          bottom: -130,
          left: -180,
          fontFamily: "'Lora', Georgia, serif",
          fontWeight: 700,
          fontSize: 500,
          letterSpacing: "-0.05em",
          color: "rgba(239,231,210,0.045)",
          scale: interpolate(local, [0, 90], [0.94, 1], {
            extrapolateRight: "clamp",
            extrapolateLeft: "clamp",
            easing: Easing.bezier(0.16, 1, 0.3, 1),
          }),
          transformOrigin: "left bottom",
          pointerEvents: "none",
          whiteSpace: "nowrap",
        }}
      >
        2M
      </div>

      <div style={{ position: "absolute", inset: 0, display: "flex", flexDirection: "column", alignItems: "center", justifyContent: "center", gap: 30, padding: "0 130px" }}>
        <Kicker delay={8} localFrame={local}>
          A ORIGEM
        </Kicker>

        <Interactive.Div
          name="CreditsHeadline"
          style={{
            ...slamIn(local, 16, 24, 28),
            fontFamily: "'Lora', Georgia, serif",
            color: colors.cream,
            fontSize: 62,
            fontWeight: 700,
            letterSpacing: "-0.02em",
            lineHeight: 1.02,
            textAlign: "center",
          }}
        >
          De onde <span style={{ color: colors.gold, fontStyle: "italic" }}>veio</span>
        </Interactive.Div>

        <div style={{ display: "flex", gap: 44, marginTop: 6 }}>
          {/* Thinking Machines */}
          <Interactive.Div
            name="CardThinking"
            style={{
              perspective: "1400px",
              transform: `rotateY(${interpolate(local, [26, 56], [58, 0], {
                extrapolateRight: "clamp",
                extrapolateLeft: "clamp",
                easing: OVERSHOOT,
              })}deg)`,
              opacity: interpolate(local, [26, 50], [0, 1], {
                extrapolateRight: "clamp",
                extrapolateLeft: "clamp",
                easing: Easing.bezier(0.16, 1, 0.3, 1),
              }),
              transformStyle: "preserve-3d",
            }}
          >
            <div
              style={{
                width: 620,
                borderRadius: 24,
                background: "linear-gradient(165deg, #F2E9D2 0%, #E4D9BB 100%)",
                padding: "34px 38px 32px",
                display: "flex",
                flexDirection: "column",
                alignItems: "center",
                gap: 16,
                boxShadow: "0 34px 70px rgba(0,0,0,0.6), inset 0 0 0 1px rgba(67,25,26,0.35)",
                position: "relative",
              }}
            >
              <div style={{ width: 400 }}>
                <Img src={staticFile("thinking-machines-logo.png")} style={{ width: "100%", display: "block" }} />
              </div>
              <div style={{ display: "flex", alignItems: "center", gap: 14 }}>
                <div style={{ width: 22, height: 3, background: colors.gold }} />
                <div style={{ fontFamily: "'Lora', Georgia, serif", fontWeight: 700, color: "#3E1514", fontSize: 26, lineHeight: 1.2, textAlign: "center" }}>
                  Inkling 2 Mini
                </div>
                <div style={{ width: 22, height: 3, background: colors.gold }} />
              </div>
              <div style={{ fontFamily: "'Segoe UI', Arial, sans-serif", fontWeight: 700, fontSize: 14, letterSpacing: "0.3em", color: "rgba(67,25,26,0.75)", textTransform: "uppercase" }}>
                Thinking Machines
              </div>
            </div>
          </Interactive.Div>

          {/* ISTA-DASLab */}
          <Interactive.Div
            name="CardQuant"
            style={{
              perspective: "1400px",
              transform: `rotateY(${interpolate(local, [40, 70], [-58, 0], {
                extrapolateRight: "clamp",
                extrapolateLeft: "clamp",
                easing: OVERSHOOT,
              })}deg)`,
              opacity: interpolate(local, [40, 64], [0, 1], {
                extrapolateRight: "clamp",
                extrapolateLeft: "clamp",
                easing: Easing.bezier(0.16, 1, 0.3, 1),
              }),
              transformStyle: "preserve-3d",
            }}
          >
            <div
              style={{
                width: 620,
                borderRadius: 24,
                background: "linear-gradient(165deg, #F2E9D2 0%, #E4D9BB 100%)",
                padding: "34px 38px 32px",
                display: "flex",
                flexDirection: "column",
                alignItems: "center",
                gap: 16,
                boxShadow: "0 34px 70px rgba(0,0,0,0.6), inset 0 0 0 1px rgba(67,25,26,0.35)",
                position: "relative",
              }}
            >
              <div style={{ width: 280, height: 280, borderRadius: 18, border: "2px solid rgba(67,25,26,0.30)", background: "#fff", display: "flex", alignItems: "center", justifyContent: "center", overflow: "hidden" }}>
                <Img src={staticFile("ista-daslab-logo.webp")} style={{ width: "86%", height: "86%", objectFit: "contain" }} />
              </div>
              <div style={{ fontFamily: "'Lora', Georgia, serif", fontWeight: 700, color: "#3E1514", fontSize: 26, lineHeight: 1.2, textAlign: "center" }}>
                ISTA-DASLab
              </div>
              <div style={{ fontFamily: "'Segoe UI', Arial, sans-serif", fontWeight: 700, fontSize: 14, letterSpacing: "0.3em", color: "rgba(67,25,26,0.75)", textTransform: "uppercase" }}>
                GSQ-RCO GGUF
              </div>
            </div>
          </Interactive.Div>
        </div>

        <Interactive.Div
          name="CreditsLine"
          style={{
            ...slamIn(local, 58, 22, 18, 0.85),
            fontFamily: "'Segoe UI', Arial, sans-serif",
            fontWeight: 700,
            fontSize: 20,
            letterSpacing: "0.18em",
            color: colors.gold,
            textTransform: "uppercase",
            textAlign: "center",
          }}
        >
          Quantização: ISTA-DASLab · GSQ-RCO GGUF
        </Interactive.Div>
      </div>

      <SlideNumber index={5} total={6} localFrame={local} />
    </AbsoluteFill>
  );
};
