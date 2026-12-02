import {
  useCurrentFrame,
  useVideoConfig,
  Interactive,
  AbsoluteFill,
  Easing,
  interpolate,
} from "remotion";
import {
  colors,
  slamIn,
  sceneWindowMotion,
  beatPulse,
  Kicker,
  Rule,
  SlideNumber,
} from "../shared";

export const HookScene = ({ start, end }: { start: number; end: number }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const motion = sceneWindowMotion(frame, start, end);
  const local = frame - start;
  const t = frame / fps;
  const pulse = beatPulse(t, 7);

  return (
    <AbsoluteFill
      name="Scene - Hook"
      style={{ opacity: motion.opacity, scale: motion.scale }}
    >
      {/* huge dim background word */}
      <div
        style={{
          position: "absolute",
          bottom: -110,
          right: -260,
          fontFamily: "'Lora', Georgia, serif",
          fontWeight: 700,
          fontSize: 560,
          letterSpacing: "-0.04em",
          color: "rgba(239,231,210,0.045)",
          scale: interpolate(local, [0, 60], [0.9, 1.02], {
            extrapolateRight: "clamp",
            extrapolateLeft: "clamp",
            easing: Easing.bezier(0.16, 1, 0.3, 1),
          }),
          transformOrigin: "right bottom",
          pointerEvents: "none",
          whiteSpace: "nowrap",
        }}
      >
        26B
      </div>

      <div style={{ position: "absolute", inset: 0, display: "flex", flexDirection: "column", alignItems: "center", justifyContent: "center", gap: 30, padding: "0 140px" }}>
        <Kicker delay={6} localFrame={local}>
          A ERA DA IA
        </Kicker>
        <Rule width={72} delay={10} localFrame={local} />

        {/* line 1: slam in */}
        <Interactive.Div
          name="Headline1"
          style={{
            ...slamIn(local, 10, 22),
            fontFamily: "'Lora', Georgia, serif",
            color: colors.cream,
            fontSize: 88,
            fontWeight: 700,
            letterSpacing: "-0.02em",
            lineHeight: 1.04,
            textAlign: "center",
          }}
        >
          Modelos de fronteira
        </Interactive.Div>

        {/* line 2: gold italic slides up */}
        <Interactive.Div
          name="Headline2"
          style={{
            ...slamIn(local, 22, 24, 36),
            fontFamily: "'Lora', Georgia, serif",
            fontStyle: "italic",
            color: colors.gold,
            fontSize: 88,
            fontWeight: 700,
            letterSpacing: "-0.02em",
            lineHeight: 1.04,
            textAlign: "center",
          }}
        >
          de meses atrás
        </Interactive.Div>

        {/* line 3: big impact line */}
        <Interactive.Div
          name="Headline3"
          style={{
            ...slamIn(local, 36, 26, 40, 0.86),
            scale: 1 + pulse * 0.016,
            transformOrigin: "center",
            fontFamily: "'Lora', Georgia, serif",
            color: colors.cream,
            fontSize: 116,
            fontWeight: 700,
            letterSpacing: "-0.03em",
            lineHeight: 0.98,
            textAlign: "center",
          }}
        >
          agora na sua máquina.
        </Interactive.Div>
      </div>

      <SlideNumber index={1} total={6} localFrame={local} />
    </AbsoluteFill>
  );
};
