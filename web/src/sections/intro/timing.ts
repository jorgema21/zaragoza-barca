const ROTATION_INTERVAL_MS = 3500;
const TITLE_DELAY_MS = 5000;
const CRESTS_DELAY_MS = 6000;
const BYLINE_DELAY_MS = 7000;
const CONTENT_DELAY_MS = 8000;

type IntroTimingOptions = {
  skipAnimation: boolean;
  valueCount: number;
  onValueChange: (index: number) => void;
  onTitleReady: () => void;
  onCrestsReady: () => void;
  onBylineReady: () => void;
  onContentReady: () => void;
};

export function startIntroTiming({
  skipAnimation,
  valueCount,
  onValueChange,
  onTitleReady,
  onCrestsReady,
  onBylineReady,
  onContentReady,
}: IntroTimingOptions) {
  function showCompleteIntro() {
    onValueChange(0);
    onTitleReady();
    onCrestsReady();
    onBylineReady();
    onContentReady();
  }

  if (skipAnimation) {
    showCompleteIntro();
    return;
  }

  const motion = window.matchMedia("(prefers-reduced-motion: reduce)");
  let elapsedIndex = 0;
  let rotationTimer: number | undefined;

  const stageTimers = [
    window.setTimeout(onTitleReady, TITLE_DELAY_MS),
    window.setTimeout(onCrestsReady, CRESTS_DELAY_MS),
    window.setTimeout(onBylineReady, BYLINE_DELAY_MS),
    window.setTimeout(onContentReady, CONTENT_DELAY_MS),
  ];

  function stopStageTimers() {
    for (const timer of stageTimers) {
      window.clearTimeout(timer);
    }
  }

  function updateMotion() {
    window.clearInterval(rotationTimer);

    if (motion.matches) {
      stopStageTimers();
      elapsedIndex = 0;
      showCompleteIntro();
      return;
    }

    rotationTimer = window.setInterval(() => {
      elapsedIndex = (elapsedIndex + 1) % valueCount;
      onValueChange(elapsedIndex);
    }, ROTATION_INTERVAL_MS);
  }

  updateMotion();
  motion.addEventListener("change", updateMotion);

  return () => {
    window.clearInterval(rotationTimer);
    stopStageTimers();
    motion.removeEventListener("change", updateMotion);
  };
}
