import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { BehaviorSubject, Observable, of, throwError } from 'rxjs';
import { catchError, finalize, map, shareReplay, tap } from 'rxjs/operators';
import { Router } from '@angular/router';

@Injectable({ providedIn: 'root' })
export class AuthService {
  private currentUserSubject = new BehaviorSubject<any>(null);
  public currentUser = this.currentUserSubject.asObservable();

  constructor(private http: HttpClient, private router: Router) {}

  public get currentUserValue() {
    return this.currentUserSubject.value;
  }

  login(credentials: any): Observable<any> {
    return this.http.post<any>(`api/Account/login`, credentials).pipe(
      map((user) => {
        sessionStorage.setItem('currentUser', JSON.stringify(user));
        this.currentUserSubject.next(user);
        return user;
      })
    );
  }

  checkAutoLogin(): Observable<any> {
    return this.http
      .post<any>('api/Account/refresh-token', {}, { withCredentials: true })
      .pipe(
        tap((user) => this.setUser(user)),
        catchError(() => {
          this.clearUser();
          return of(null);
        })
      );
  }

  logout() {
    this.http
      .post('api/Account/logout', {}, { withCredentials: true })
      .subscribe({ error: () => {} });
    sessionStorage.removeItem('currentUser');
    this.currentUserSubject.next(null);
    this.router.navigate(['/auth/login']);
  }
  hasPermission(permissionName: string): boolean {
    const user = this.currentUserValue;
    if (!user || !user.permissions) return false;

    const normalize = (str: string) => {
      return str
        .toLowerCase()
        .normalize('NFD')
        .replace(/[\u0300-\u036f]/g, '') // Loại bỏ các dấu tiếng Việt
        .replace(/đ/g, 'd')
        .trim();
    };

    const target = normalize(permissionName);
    return user.permissions.some((p: string) => normalize(p) === target);
  }
  private setUser(user: any) {
    sessionStorage.setItem('currentUser', JSON.stringify(user));
    this.currentUserSubject.next(user);
  }

  private clearUser() {
    sessionStorage.removeItem('currentUser');
    this.currentUserSubject.next(null);
  }
}
