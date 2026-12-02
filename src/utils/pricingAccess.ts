/**
 * Super Admin / Avalift team may enable/disable ride types.
 * Mirrors backend pricingAccessHelper: JWT org * or 1, or role_id 5.
 */
export function canManageOrgRideTypes(): boolean {
  if (typeof window === "undefined") return false;

  const allowedOrg = localStorage.getItem("allowedOrganization");
  const rolesRaw = localStorage.getItem("roles");
  let roles: string[] = [];
  try {
    roles = rolesRaw ? JSON.parse(rolesRaw) : [];
  } catch {
    roles = [];
  }

  const isSuper =
    roles.includes("admin.zeizzu.super") ||
    roles.some((r) => String(r).toLowerCase().includes("super"));

  return (
    allowedOrg === "*" ||
    allowedOrg === "1" ||
    isSuper
  );
}

export const ORG_RATE_TYPE_OPTIONS = [
  { key: "fixed", label: "Fixed" },
  { key: "base_fare", label: "Base Fare" },
  { key: "per_min", label: "Per Minute" },
  { key: "half_day", label: "Half Day" },
  { key: "full_day", label: "Full Day" },
  { key: "rta_test", label: "RTA Test" },
  { key: "garage_ride", label: "Garage Ride" },
  { key: "pet_ride", label: "Pet Ride" },
] as const;
