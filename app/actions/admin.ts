"use server";

import { isAccountRole, isUserType } from "@/lib/account-role";
import { accountSections } from "@/lib/account-sections";
import { deleteManagedAccount, sendManagedPasswordReset, updateManagedAccount } from "@/lib/admin-accounts";

export async function saveManagedAccount(userId: string, role: string, userType: string, eventReminders: boolean, sections: string[]) {
  if (!isAccountRole(role)) return { error: "תפקיד אינו תקין" };
  if (!isUserType(userType)) return { error: "סוג המשתמש אינו תקין" };
  return updateManagedAccount(userId, role, userType, eventReminders, accountSections(sections));
}

export async function resetManagedPassword(userId: string) {
  return sendManagedPasswordReset(userId);
}

export async function removeManagedAccount(userId: string) {
  return deleteManagedAccount(userId);
}
