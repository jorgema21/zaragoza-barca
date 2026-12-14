const ROTATION_INTERVAL_MS = 4100;
const TITLE_DELAY_MS = 5850;
const CRESTS_DELAY_MS = 6550;
const BYLINE_DELAY_MS = 7250;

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
  }

  onContentReady();
  if (skipAnimation) {
    showCompleteIntro();
    return;
  }

  const motion = window.matchMedia("(prefers-reduced-motion: reduce)");
  let elapsedIndex = 0;
  let firstRotation: number | undefined;
  let rotationTimer: number | undefined;

  const stageTimers = [
    window.setTimeout(onTitleReady, TITLE_DELAY_MS),
    window.setTimeout(onCrestsReady, CRESTS_DELAY_MS),
    window.setTimeout(onBylineReady, BYLINE_DELAY_MS),
  ];

  function stopStageTimers() {
    for (const timer of stageTimers) {
      window.clearTimeout(timer);
    }
  }

  function updateMotion() {
    window.clearTimeout(firstRotation);
    window.clearInterval(rotationTimer);

    if (motion.matches) {
      stopStageTimers();
      elapsedIndex = 0;
      showCompleteIntro();
      return;
    }

    function rotate() {
      elapsedIndex = (elapsedIndex + 1) % valueCount;
      onValueChange(elapsedIndex);
    }

    firstRotation = window.setTimeout(() => {
      rotate();
      rotationTimer = window.setInterval(rotate, ROTATION_INTERVAL_MS);
    }, 5100);
  }

  updateMotion();
  motion.addEventListener("change", updateMotion);

  return () => {
    window.clearTimeout(firstRotation);
    window.clearInterval(rotationTimer);
    stopStageTimers();
    motion.removeEventListener("change", updateMotion);
  };
}
