// Use Liquid Glass's actual Sweep for the three landing choices only.
// The native anchor remains functional if the optional enhancement is unavailable.
import { sweepFrom, sweepPage } from './vendor/liquid-glass/glass-sweep.js';

for (const link of document.querySelectorAll('.entry-card')) {
  link.addEventListener('click', event => {
    if (event.defaultPrevented || event.button !== 0 || event.metaKey ||
        event.ctrlKey || event.shiftKey || event.altKey ||
        matchMedia('(prefers-reduced-motion: reduce)').matches) return;
    const hash = link.hash;
    const target = document.getElementById(hash.slice(1));
    if (!target) return;
    const change = () => {
      if (location.hash !== hash) history.pushState(null, '', hash);
      target.scrollIntoView({behavior:'instant'});
      target.focus({preventScroll:true});
    };
    try {
      if (sweepPage({
        ...sweepFrom(link, 'center'), keep: undefined, under: null,
        colors: ['#213f58','#658940','#d9e89d','#fffdf6'],
        tune: {gather: 180, snap: 250, edge: .65},
        work: Promise.resolve(), change
      })) event.preventDefault();
    } catch (error) {
      // Navigation still works on a browser with a missing graphics capability.
      console.warn('Transición visual no disponible:', error);
    }
  });
}
