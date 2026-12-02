import {
  useCurrentFrame,
  useVideoConfig,
  interpolate,
  Easing,
  Interactive,
  AbsoluteFill,
} from "remotion";
import {
  colors,
  entrance,
  slamIn,
  sceneWindowMotion,
  beatPulse,
  SlideNumber,
} from "../shared";

const OVERSHOOT = Easing.bezier(0.22, 1.35, 0.36, 1);

export const FinalScene = ({ start, end }: { start: number; end: number }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const motion = sceneWindowMotion(frame, start, end, 12, 24);
  const local = frame - start;
  const t = frame / fps;
  const pulse = beatPulse(t, 6);

  // gentle fade out at the very end
  const out = interpolate(frame, [end - 26, end], [1, 0], {
    extrapolateRight: "clamp",
    extrapolateLeft: "clamp",
    easing: Easing.bezier(0.4, 0, 0.6, 1),
  });
  const opacity = motion.opacity * out;

  return (
    <AbsoluteFill
      name="Scene - Final"
      style={{ opacity, scale: motion.scale }}
    >
      {/* watermark */}
      <div
        style={{
          position: "absolute",
          top: -70,
          right: -210,
          fontFamily: "'Lora', Georgia, serif",
          fontWeight: 700,
          fontSize: 520,
          letterSpacing: "-0.05em",
          color: "rgba(239,231,210,0.045)",
          scale: interpolate(local, [0, 90], [0.94, 1], {
            extrapolateRight: "clamp",
            extrapolateLeft: "clamp",
            easing: Easing.bezier(0.16, 1, 0.3, 1),
          }),
          transformOrigin: "right top",
          pointerEvents: "none",
          whiteSpace: "nowrap",
        }}
      >
        IA
      </div>

      <div style={{ position: "absolute", inset: 0, display: "flex", flexDirection: "column", alignItems: "center", justifyContent: "center", gap: 26, padding: "0 170px" }}>
        {/* brand kicker with sweep rules */}
        <div style={{ display: "flex", alignItems: "center", gap: 24 }}>
          <div style={{ width: 70, height: 3, background: colors.gold, borderRadius: 2, transform: `scaleX(${interpolate(local, [6, 32], [0, 1], { extrapolateRight: "clamp", extrapolateLeft: "clamp", easing: OVERSHOOT })})`, transformOrigin: "right", boxShadow: "0 0 14px rgba(217,176,85,0.6)" }} />
          <Interactive.Div
            name="FinalKicker"
            style={{
              ...entrance(local, 14, 20, 12),
              fontFamily: "'Segoe UI', Arial, sans-serif",
              fontWeight: 700,
              fontSize: 17,
              letterSpacing: "0.46em",
              color: colors.gold,
              textTransform: "uppercase",
            }}
          >
            Caderno Enade
          </Interactive.Div>
          <div style={{ width: 70, height: 3, background: colors.gold, borderRadius: 2, transform: `scaleX(${interpolate(local, [6, 32], [0, 1], { extrapolateRight: "clamp", extrapolateLeft: "clamp", easing: OVERSHOOT })})`, transformOrigin: "left", boxShadow: "0 0 14px rgba(217,176,85,0.6)" }} />
        </div>

        {/* line 1 slam */}
        <Interactive.Div
          name="FinalLine1"
          style={{
            ...slamIn(local, 20, 26, 30),
            fontFamily: "'Lora', Georgia, serif",
            color: colors.cream,
            fontSize: 76,
            fontWeight: 700,
            letterSpacing: "-0.02em",
            lineHeight: 1.06,
            textAlign: "center",
          }}
        >
          Este vídeo foi feito
        </Interactive.Div>

        {/* line 2: gold heartbeat */}
        <Interactive.Div
          name="FinalLine2"
          style={{
            ...slamIn(local, 36, 26, 36, 0.82),
            scale: 1 + pulse * 0.022,
            transformOrigin: "center",
            fontFamily: "'Lora', Georgia, serif",
            fontStyle: "italic",
            color: colors.gold,
            fontSize: 138,
            fontWeight: 700,
            letterSpacing: "-0.03em",
            lineHeight: 1.0,
            textAlign: "center",
            textShadow: `0 0 ${18 + pulse * 44}px rgba(217,176,85,${0.42 + pulse * 0.5})`,
          }}
        >
          pelo próprio <span style={{ fontStyle: "normal" }}>Inkling</span>.
        </Interactive.Div>

        <Interactive.Div
          name="FinalSub"
          style={{
            ...entrance(local, 56, 30),
            fontFamily: "'Lora', Georgia, serif",
            fontStyle: "italic",
            color: colors.creamDim,
            fontSize: 26,
            lineHeight: 1.35,
            textAlign: "center",
          }}
        >
          o app e o vídeo — construídos com a própria IA
        </Interactive.Div>
      </div>

      <SlideNumber index={6} total={6} localFrame={local} />
    </AbsoluteFill>
  );
};
