import { expect, test } from '@playwright/test';

test('affiche le parcours de bienvenue sur une nouvelle session', async ({ page }) => {
  await page.goto('/');
  await expect(page.getByRole('heading', { name: /Bienvenue sur/ })).toBeVisible();
  await expect(page.getByText('Ton bac, à ton rythme')).toBeVisible();
  await expect(page.getByRole('button', { name: /Créer mon espace/ })).toBeVisible();
});
