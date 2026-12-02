import React from "react";
import {
  AbsoluteFill,
  Interactive,
  interpolate,
  useCurrentFrame,
  useVideoConfig,
  Easing,
} from "remotion";

// ----- Palette: one palette (cream / maroon / gold) -----
export const colors = {
  bg: "#150A09",
  bgWarm: "#241010",
  maroon: "#43191a",
  cream: "#EFE7D2",
  creamDim: "rgba(239,231,210,0.60)",
  creamFaint: "rgba(239,231,210,0.34)",
  gold: "#D9B055",
  goldDim: "rgba(217,176,85,0.55)",
  goldFaint: "rgba(217,176,85,0.28)",
};

// ----- Music beat grid (global, from audio analysis) -----
export const BEAT = 0.49;
export const BEAT_PHASE = 0.18;

export const beatPulse = (tSeconds: number, decay = 7) => {
  const phase = (tSeconds - BEAT_PHASE) / BEAT;
  if (phase < 0) return 0;
  const k = Math.floor(phase);
  const dt = tSeconds - (k * BEAT + BEAT_PHASE);
  return Math.exp(-dt * decay);
};

// ----- Scene windowing (layers) -----
export const sceneWindowMotion = (
  frame: number,
  start: number,
  end: number,
  fade = 10,
  outFade = 8,
) => {
  if (frame < start || frame >= end) return { opacity: 0, scale: 1, translate: "0px" };
  const opacity = interpolate(
    frame,
    [start, start + fade, end - outFade, end],
    [0, 1, 1, 0],
    { extrapolateRight: "clamp", extrapolateLeft: "clamp", easing: Easing.bezier(0.16, 1, 0.3, 1) },
  );
  // enter: slightly oversized and rising into place
  const local = frame - start;
  const enterScale = interpolate(local, [0, 22], [1.045, 1], {
    extrapolateRight: "clamp",
    extrapolateLeft: "clamp",
    easing: Easing.bezier(0.16, 1, 0.3, 1),
  });
  const exitScale =
    frame >= end - outFade
      ? interpolate(frame, [end - outFade, end], [1, 0.955], {
          extrapolateRight: "clamp",
          extrapolateLeft: "clamp",
          easing: Easing.bezier(0.4, 0, 1, 0.4),
        })
      : 1;
  return { opacity, scale: enterScale * exitScale, translate: "0px" };
};

export const sceneOpacity = (
  frame: number,
  start: number,
  end: number,
  fade = 10,
  outFade = 8,
) => sceneWindowMotion(frame, start, end, fade, outFade).opacity;

// ----- Entrance: strong slam with overshoot -----
export const slamIn = (
  localFrame: number,
  delay = 0,
  span = 22,
  dy = 30,
  startScale = 0.92,
) => {
  const ease = Easing.bezier(0.22, 1.35, 0.36, 1);
  return {
    opacity: interpolate(localFrame, [delay, delay + span], [0, 1], {
      extrapolateRight: "clamp",
      extrapolateLeft: "clamp",
      easing: Easing.bezier(0.16, 1, 0.3, 1),
    }),
    scale: interpolate(localFrame, [delay, delay + span], [startScale, 1], {
      extrapolateRight: "clamp",
      extrapolateLeft: "clamp",
      easing: ease,
      output: "perceptual-scale",
    }),
    translate: `0px ${interpolate(localFrame, [delay, delay + span], [dy, 0], {
      extrapolateRight: "clamp",
      extrapolateLeft: "clamp",
      easing: Easing.bezier(0.16, 1, 0.3, 1),
    })}px`,
  };
};

// ----- Easier soft entrance -----
export const entrance = (localFrame: number, delay = 0, span = 22, dy = 26) => {
  return {
    opacity: interpolate(localFrame, [delay, delay + span], [0, 1], {
      extrapolateRight: "clamp",
      extrapolateLeft: "clamp",
      easing: Easing.bezier(0.16, 1, 0.3, 1),
    }),
    translate: `0px ${interpolate(localFrame, [delay, delay + span], [dy, 0], {
      extrapolateRight: "clamp",
      extrapolateLeft: "clamp",
      easing: Easing.bezier(0.16, 1, 0.3, 1),
    })}px`,
  };
};

export const sceneLocalFrame = (startFrame: number, frame: number) => frame - startFrame;

// ----- CountUp: animated number -----
export const CountUp = ({
  localFrame,
  delay = 0,
  span = 48,
  target,
  suffix = "",
  decimals = 0,
  style,
}: {
  localFrame: number;
  delay?: number;
  span?: number;
  target: number;
  suffix?: string;
  decimals?: number;
  style?: React.CSSProperties;
}) => {
  const v = interpolate(localFrame, [delay, delay + span], [0, target], {
    extrapolateRight: "clamp",
    extrapolateLeft: "clamp",
    easing: Easing.bezier(0.16, 1, 0.3, 1),
  });
  const { opacity } = entrance(localFrame, delay, 16, 12);
  return (
    <div style={{ opacity, fontFamily: "'Lora', Georgia, serif", ...style }}>
      {v.toFixed(decimals)}
      {suffix}
    </div>
  );
};

// ----- Backdrop: one palette, lined paper, warm beat glow + vignette -----
export const Backdrop = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const t = frame / fps;
  const pulse = beatPulse(t, 7);

  return (
    <AbsoluteFill name="Backdrop">
      <div
        style={{
          position: "absolute",
          inset: 0,
          background: `radial-gradient(120% 90% at 50% -10%, ${colors.bgWarm} 0%, ${colors.bg} 62%)`,
        }}
      />
      {/* lined paper */}
      <div
        style={{
          position: "absolute",
          inset: 0,
          background: `repeating-linear-gradient(0deg, transparent 0px, transparent 46px, rgba(217,176,85,0.05) 47px)`,
          maskImage:
            "linear-gradient(180deg, rgba(0,0,0,0.85) 0%, rgba(0,0,0,0.35) 45%, rgba(0,0,0,0.9) 100%)",
          WebkitMaskImage:
            "linear-gradient(180deg, rgba(0,0,0,0.85) 0%, rgba(0,0,0,0.35) 45%, rgba(0,0,0,0.9) 100%)",
        }}
      />
      {/* warm pool bottom-left — swells on beats */}
      <div
        style={{
          position: "absolute",
          bottom: -340,
          left: -340,
          width: 1240,
          height: 1240,
          borderRadius: "50%",
          background: `radial-gradient(closest-side, rgba(217,176,85,${0.10 + pulse * 0.18}) 0%, rgba(217,176,85,0) 72%)`,
          mixBlendMode: "screen",
          filter: "blur(20px)",
        }}
      />
      {/* warm pool top-right */}
      <div
        style={{
          position: "absolute",
          top: -420,
          right: -420,
          width: 1000,
          height: 1000,
          borderRadius: "50%",
          background: `radial-gradient(closest-side, rgba(217,176,85,${0.06 + pulse * 0.14}) 0%, rgba(217,176,85,0) 70%)`,
          mixBlendMode: "screen",
          filter: "blur(28px)",
        }}
      />
      {/* vignette */}
      <div
        style={{
          position: "absolute",
          inset: 0,
          background:
            "radial-gradient(115% 85% at 50% 45%, rgba(0,0,0,0) 42%, rgba(0,0,0,0.55) 100%)",
        }}
      />
    </AbsoluteFill>
  );
};

// ----- Beat flash: a hot light flicker just on the beat -----
export const BeatFlash = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const pulse = beatPulse(frame / fps, 11);
  return (
    <div
      style={{
        position: "absolute",
        inset: 0,
        pointerEvents: "none",
        background: `radial-gradient(95% 95% at 50% 50%, rgba(239,231,210,${pulse * 0.07}) 0%, rgba(239,231,210,0) 72%)`,
        mixBlendMode: "screen",
      }}
    />
  );
};

// ----- Kicker: letterspaced sans-serif label, expands on entry -----
export const Kicker = ({
  children,
  delay = 0,
  localFrame,
}: {
  children: React.ReactNode;
  delay?: number;
  localFrame: number;
}) => {
  const { opacity, translate } = entrance(localFrame, delay, 20, 14);
  const letterSpacing = interpolate(localFrame, [delay, delay + 28], [0.28, 0.44], {
    extrapolateRight: "clamp",
    extrapolateLeft: "clamp",
    easing: Easing.bezier(0.16, 1, 0.3, 1),
  });
  return (
    <Interactive.Div
      name="Kicker"
      style={{
        opacity,
        translate,
        letterSpacing: `${letterSpacing}em`,
        fontFamily: "'Segoe UI', Arial, sans-serif",
        fontWeight: 700,
        fontSize: 19,
        color: colors.gold,
        textTransform: "uppercase",
        whiteSpace: "nowrap",
      }}
    >
      {children}
    </Interactive.Div>
  );
};

// ----- thin gold rule -----
export const Rule = ({
  width = 120,
  delay = 0,
  localFrame,
  align = "center",
}: {
  width?: number;
  delay?: number;
  localFrame: number;
  align?: "center" | "left" | "right";
}) => {
  const scale = interpolate(localFrame, [delay, delay + 26], [0, 1], {
    extrapolateRight: "clamp",
    extrapolateLeft: "clamp",
    easing: Easing.bezier(0.16, 1, 0.3, 1),
  });
  const alignStyle = align === "center" ? "center" : align === "left" ? "flex-start" : "flex-end";
  return (
    <div style={{ display: "flex", justifyContent: alignStyle, width: "100%" }}>
      <div
        style={{
          width,
          height: 3,
          borderRadius: 2,
          background: colors.gold,
          boxShadow: "0 0 12px rgba(217,176,85,0.6)",
          transformOrigin: align === "right" ? "right" : "left",
          scale,
        }}
      />
    </div>
  );
};

// ----- Slide number: broadcast-style indicator -----
export const SlideNumber = ({
  index,
  total,
  localFrame,
  delay = 26,
}: {
  index: number;
  total: number;
  localFrame: number;
  delay?: number;
}) => {
  const { opacity } = entrance(localFrame, delay, 24, 10);
  return (
    <div
      style={{
        position: "absolute",
        right: 78,
        bottom: 44,
        opacity,
        display: "flex",
        alignItems: "center",
        gap: 14,
      }}
    >
      <div style={{ width: 44, height: 2, background: colors.gold }} />
      <Interactive.Div
        name="SlideNumber"
        style={{
          fontFamily: "'Segoe UI', Arial, sans-serif",
          fontWeight: 700,
          letterSpacing: "0.3em",
          fontSize: 15,
          color: colors.creamDim,
        }}
      >
        {String(index).padStart(2, "0")} / {String(total).padStart(2, "0")}
      </Interactive.Div>
    </div>
  );
};

// ----- Phone frame (product showcase) -----
export const PhoneFrame = ({
  src,
  width = 400,
  angle = -5,
  y = 0,
  children,
}: {
  src?: string;
  width?: number;
  angle?: number;
  y?: number;
  children?: React.ReactNode;
}) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const t = frame / fps;
  const float = Math.sin(t * 2.1) * 12;
  return (
    <div
      style={{
        position: "relative",
        width,
        aspectRatio: "1080 / 2400",
        borderRadius: 34,
        transform: `perspective(1400px) rotateY(${-angle}deg) rotateZ(${angle * 0.45}deg) translateY(${float + y}px)`,
        background: "#0C0605",
        padding: 14,
        border: "2px solid rgba(217,176,85,0.55)",
        boxShadow:
          "0 50px 90px rgba(0,0,0,0.75), 0 0 0 1px rgba(255,255,255,0.04), inset 0 0 0 1px rgba(0,0,0,0.5)",
        overflow: "hidden",
      }}
    >
      <div style={{ position: "relative", width: "100%", height: "100%", borderRadius: 26, overflow: "hidden", background: "#fff" }}>
        {src ? (
          <img src={src} alt="" style={{ width: "100%", height: "100%", objectFit: "cover", display: "block" }} />
        ) : (
          children
        )}
      </div>
      <div
        style={{
          position: "absolute",
          inset: 0,
          borderRadius: 34,
          background: "linear-gradient(140deg, rgba(255,255,255,0.10) 0%, rgba(255,255,255,0) 30%)",
          pointerEvents: "none",
        }}
      />
    </div>
  );
};
