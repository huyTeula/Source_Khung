import { HttpClientModule, HTTP_INTERCEPTORS } from '@angular/common/http';
import { APP_INITIALIZER, NgModule } from '@angular/core';
import { BrowserModule } from '@angular/platform-browser';
import { DangNhapComponent } from './dang-nhap/dang-nhap.component';
import { BrowserAnimationsModule } from '@angular/platform-browser/animations';
import { AppRoutingModule } from './app-routing.module';
import { AppComponent } from './app.component';
import { AuthService } from '../auth/auth.service';
import { FormsModule, ReactiveFormsModule } from '@angular/forms';
import { CommonModule, NgOptimizedImage } from '@angular/common';
import { HasPermissionDirective } from '../auth/has-permission.directive';
import { HomeComponent } from './home/home.component';
import { AgGridModule } from 'ag-grid-angular';
import { SidebarComponent } from './components/sidebar/sidebar.component';
import { LoadingComponent } from './components/loading/loading.component';
import { HttpLoadingInterceptor } from './interceptors/http-loading.interceptor';
import { RoleComponent } from './role/role.component';
import { UserComponent } from './user/user.component';
import { ChiNhanhInterceptor } from '../app/interceptors/chi-nhanh.interceptor';
import { firstValueFrom } from 'rxjs';
import { ToastrModule } from 'ngx-toastr';
import { AllCommunityModule, ModuleRegistry, _getGlobalGridOption } from 'ag-grid-community';
import { NgxPrintDirective } from 'ngx-print';
import { NavbarComponent } from './components/navbar/navbar.component';
import { MatPaginatorModule } from '@angular/material/paginator';

ModuleRegistry.registerModules([AllCommunityModule]);
export function appInitializer(authService: AuthService) {
  return () => firstValueFrom(authService.checkAutoLogin());
}
@NgModule({
  declarations: [
    AppComponent,
    DangNhapComponent,
    HasPermissionDirective,
    HomeComponent,
    SidebarComponent,
    LoadingComponent,
    RoleComponent,
    UserComponent,
    NavbarComponent,
  ],
  imports: [
    BrowserModule, HttpClientModule,
    BrowserAnimationsModule,
    CommonModule,
    AppRoutingModule,
    FormsModule,
    ReactiveFormsModule,
    NgOptimizedImage,
    AgGridModule,
    ToastrModule.forRoot({
      closeButton: true
    }),
    NgxPrintDirective,
    MatPaginatorModule,
  ],
    providers: [
      { provide: HTTP_INTERCEPTORS, useClass: ChiNhanhInterceptor, multi: true },
      { provide: APP_INITIALIZER, useFactory: appInitializer, multi: true, deps: [AuthService] },
      { provide: HTTP_INTERCEPTORS, useClass: HttpLoadingInterceptor, multi: true },
      { provide: 'AnimationSync', useValue: { sync: true } },
      
  ],
  bootstrap: [AppComponent]
})

export class AppModule { }

