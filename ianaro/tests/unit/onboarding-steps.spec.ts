import { mount } from '@vue/test-utils';
import { describe, expect, it } from 'vitest';

import OnboardingSteps from '@/components/OnboardingSteps.vue';

describe('OnboardingSteps', () => {
  it('expose l’étape courante et le nombre total d’étapes', () => {
    const wrapper = mount(OnboardingSteps, {
      props: { current: 2, total: 3 },
    });

    const progressbar = wrapper.get('[role="progressbar"]');
    expect(progressbar.attributes('aria-valuenow')).toBe('2');
    expect(progressbar.attributes('aria-valuemax')).toBe('3');
    expect(progressbar.attributes('aria-label')).toBe('Étape 2 sur 3');
    expect(wrapper.findAll('.seg')).toHaveLength(3);
    expect(wrapper.findAll('.seg.on')).toHaveLength(2);
  });

  it('marque uniquement les étapes atteintes', () => {
    const wrapper = mount(OnboardingSteps, {
      props: { current: 1, total: 4 },
    });

    expect(wrapper.findAll('.seg')).toHaveLength(4);
    expect(wrapper.findAll('.seg.on')).toHaveLength(1);
    expect(wrapper.findAll('.seg.current')).toHaveLength(1);
  });
});
