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
  Kicker,
  SlideNumber,
  CountUp,
} from "../shared";

export const HardwareScene = ({ start, end }: { start: number; end: number }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const motion = sceneWindowMotion(frame, start, end);
  const local = frame - start;
  const t = frame / fps;
  const pulse = beatPulse(t, 7);

  return (
    <AbsoluteFill
      name="Scene - Hardware"
      style={{ opacity: motion.opacity, scale: motion.scale }}
    >
      {/* huge dim watermark */}
      <div
        style={{
          position: "absolute",
          top: -60,
          right: -200,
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
        16GB
      </div>

      <div style={{ position: "absolute", inset: 0, display: "flex", flexDirection: "column", alignItems: "center", justifyContent: "center", gap: 30, padding: "0 140px" }}>
        <Kicker delay={6} localFrame={local}>
          OS SELOS
        </Kicker>

        {/* card A — cream seal */}
        <Interactive.Div
          name="SeloA"
          style={{
            ...slamIn(local, 16, 24, 28, 0.7),
            width: 1180,
            borderRadius: 26,
            background: "linear-gradient(160deg, #F2E9D2 0%, #E3D8BC 100%)",
            padding: "46px 64px 50px",
            display: "flex",
            flexDirection: "column",
            alignItems: "center",
            gap: 14,
            boxShadow:
              `0 40px 80px rgba(0,0,0,0.65), inset 0 0 0 1px rgba(67,25,26,0.35), 0 0 ${10 + pulse * 46}px rgba(217,176,85,${0.45 + pulse * 0.4})`,
            position: "relative",
          }}
        >
          <div
            style={{
              fontFamily: "'Lora', Georgia, serif",
              fontWeight: 700,
              color: "#3E1514",
              fontSize: 58,
              letterSpacing: "-0.01em",
              lineHeight: 1,
              whiteSpace: "nowrap",
            }}
          >
            Inkling 2 Mini
            <span style={{ color: "#B34A3B" }}> · </span>
            <span style={{ color: "#3E1514" }}>RTX 5060 Ti 16 GB</span>
          </div>
          <div style={{ width: 300, height: 3, borderRadius: 2, background: "rgba(67,25,26,0.55)" }} />
          <div
            style={{
              fontFamily: "'Segoe UI', Arial, sans-serif",
              fontWeight: 700,
              fontSize: 17,
              letterSpacing: "0.34em",
              color: "rgba(67,25,26,0.75)",
              textTransform: "uppercase",
            }}
          >
            Modelo de fronteira num PC
          </div>
          {/* inner seal ring, rotates slowly */}
          <div
            style={{
              position: "absolute",
              inset: 13,
              border: "2px solid rgba(217,176,85,0.8)",
              borderRadius: 18,
              pointerEvents: "none",
              scale: 1 + pulse * 0.02,
            }}
          />
        </Interactive.Div>

        {/* card B — dark with gold */}
        <Interactive.Div
          name="SeloB"
          style={{
            ...slamIn(local, 38, 24, 28, 0.7),
            width: 1180,
            borderRadius: 26,
            background: "rgba(34,14,13,0.92)",
            border: "3px solid rgba(217,176,85,0.6)",
            padding: "34px 64px",
            display: "flex",
            alignItems: "center",
            justifyContent: "space-between",
            gap: 32,
            boxShadow: "0 40px 80px rgba(0,0,0,0.55)",
            position: "relative",
          }}
        >
          <CountUp
            localFrame={local}
            delay={46}
            span={44}
            target={26}
            suffix="B"
            style={{
              fontSize: 66,
              fontWeight: 700,
              color: colors.cream,
              lineHeight: 1,
              letterSpacing: "-0.02em",
            }}
          />
          <div style={{ width: 3, height: 86, background: "rgba(217,176,85,0.55)", borderRadius: 2 }} />
          <div
            style={{
              fontFamily: "'Segoe UI', Arial, sans-serif",
              fontWeight: 700,
              color: colors.gold,
              fontSize: 30,
              letterSpacing: "0.12em",
              textTransform: "uppercase",
              lineHeight: 1.15,
              textAlign: "center",
            }}
          >
            ~3 <span style={{ fontSize: 34 }}>bits</span>
          </div>
          <div
            style={{
              fontFamily: "'Lora', Georgia, serif",
              fontWeight: 700,
              fontStyle: "italic",
              color: colors.creamDim,
              fontSize: 24,
              textAlign: "center",
              lineHeight: 1.3,
              maxWidth: 380,
            }}
          >
            parâmetros em <b style={{ color: "rgba(239,231,210,0.9)" }}>placa comum</b>
          </div>
        </Interactive.Div>

        <Interactive.Div
          name="HardwareCaption"
          style={{
            ...entrance(local, 58, 26),
            fontFamily: "'Lora', Georgia, serif",
            fontStyle: "italic",
            color: colors.creamDim,
            fontSize: 24,
            lineHeight: 1.3,
            textAlign: "center",
            maxWidth: 900,
          }}
        >
          fronteira de meses atrás — na sua máquina
        </Interactive.Div>
      </div>

      <SlideNumber index={4} total={6} localFrame={local} />
    </AbsoluteFill>
  );
};
