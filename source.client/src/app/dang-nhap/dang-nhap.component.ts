import { Component, OnInit } from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { AuthService } from '../../auth/auth.service';
import { ToastrService } from "ngx-toastr";

@Component({
  selector: 'app-dang-nhap',
  standalone: false,
  templateUrl: './dang-nhap.component.html',
  styleUrl: './dang-nhap.component.css'
})
export class DangNhapComponent implements OnInit {
  loginData = { userName: '', password: '' };
  loading = false;
  error = '';

  constructor(
    private authService: AuthService,
    private router: Router,
    private route: ActivatedRoute,
    private toastrService: ToastrService
  ) {
    // Nếu đã login rồi thì đẩy vào trang chủ luôn
    if (this.authService.currentUserValue) {
        this.router.navigate(['/']);
    }
  }

  ngOnInit(): void {}

  onSubmit(): void {
    if (!this.loginData.userName || !this.loginData.password) {
      this.error = 'Vui lòng nhập đầy đủ tài khoản và mật khẩu';
      return;
    }

    this.loading = true;
    this.error = '';

    this.authService.login(this.loginData).subscribe({
      next:() => {
        // Đăng nhập thành công, chuyển hướng về trang chủ hoặc trang trước đó
        this.toastrService.success('Đăng nhập thành công');
        const returnUrl = this.route.snapshot.queryParams['returnUrl'] || '/';
        this.router.navigateByUrl(returnUrl);
      },
      error:() => {
        this.error = 'Tên đăng nhập hoặc mật khẩu không chính xác';
        this.loading = false;
      }
    });
  }
}
