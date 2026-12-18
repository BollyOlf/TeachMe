import { alertController, toastController } from '@ionic/vue';

export async function toast(message: string): Promise<void> {
  const t = await toastController.create({ message, duration: 1800, position: 'top' });
  await t.present();
}

export async function confirmAction(header: string, message: string, confirmText: string): Promise<boolean> {
  const a = await alertController.create({
    header,
    message,
    buttons: [{ text: 'Annuler', role: 'cancel' }, { text: confirmText, role: 'confirm' }],
  });
  await a.present();
  const { role } = await a.onDidDismiss();
  return role === 'confirm';
}
