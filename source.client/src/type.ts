export interface MainTab {
  id: string;
  label: string;
  icon: string;
  route: string | null;
  appHasPermission?: string;
}
export interface SubTab {
  id: string;
  label: string;
  icon: string;
  route: string;
  parentId: string; // xác định rõ subtab này thuộc main tab nào
  appHasPermission?: string;
}
export interface PermissionResult {
  permissionId: number;
}
export interface RoleSaveRequest {
  roleId: number;
  tenRole: string;
  permissionIds: number[];
  userIds: number[];
}
export interface RoleRow {
  roleId: number;
  tenRole: string;
  isActived: boolean;
  isDeleted: boolean;
}
export interface PermissionRow {
  permissionId: number;
  permissionName: string;
  component: string;
  isActived: boolean;
}
export interface UserRow {
  userId: number;
  userName: string;
  tenNguoiDung: string;
  chiNhanhId: number;
  tenChiNhanh: string;
  isActived: boolean;
}
export interface UserRoleRow {
  userId: number;
  roleId: number;
}
export interface UserSaveRequest {
  userId: number;
  userName: string;
  tenNguoiDung: string;
  chiNhanhId: number;
  password: string; // rỗng khi sửa và không đổi pass -> backend tự giữ nguyên
  roleIds: number[];
}