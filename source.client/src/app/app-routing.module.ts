import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';
import { DangNhapComponent } from './dang-nhap/dang-nhap.component';
import { AuthGuard } from '../auth/auth.guard';
import { HomeComponent } from './home/home.component';
import { UserComponent } from './user/user.component';
import { RoleComponent } from './role/role.component';

const routes: Routes = [
  { path: 'auth/login', component: DangNhapComponent },
  // Các route cần đăng nhập (được bảo vệ bởi AuthGuard)
  {
    path: '',
    canActivate: [AuthGuard],
    children: [
      { path: '', redirectTo: 'home', pathMatch: 'full' },
      {
        path: 'home', component: HomeComponent
      },
      
      {
        path: 'user', component: UserComponent,
        data: { permission: 'Xem user' }
      },
      {
        path: 'role', component: RoleComponent,
        data: { permission: 'Xem role' }
      },
      
      // { path: 'nhan-vien/create', component: NhanVienFormComponent, data: { permission: 'Thêm nhân viên' } },
      // { path: 'nhan-vien/edit/:nhanVienId', component: NhanVienFormComponent, data: { permission: 'Sửa nhân viên' } },
      // { path: 'nhan-vien/detail/:nhanVienId', component: NhanVienDetailComponent, data: { permission: 'Xem chi tiết nhân viên' } },
      // {
      //   path: 'ung-vien', component: UngVienComponent,
      //   data: { permission: 'Xem ứng viên' }
      // },
      
    ]
  },

  // Mặc định nếu không khớp route nào thì về login hoặc trang chính (Guard sẽ tự xử lý)
  { path: '**', redirectTo: 'home' }
];

@NgModule({
  imports: [RouterModule.forRoot(routes, { useHash: true })],
  exports: [RouterModule]
})
export class AppRoutingModule { }
