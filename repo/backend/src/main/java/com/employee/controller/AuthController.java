package com.employee.controller;

import com.employee.common.Result;
import com.employee.dto.LoginRequest;
import com.employee.dto.LoginResponse;
import com.employee.entity.AdminUser;
import com.employee.service.AuthService;
import com.employee.utils.JwtUtil;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
@Tag(name = "认证管理", description = "用户登录相关接口")
public class AuthController {
    private final AuthService authService;
    private final JwtUtil jwtUtil;
    
    @PostMapping("/login")
    @Operation(summary = "用户登录", description = "用户名密码登录")
    public Result<LoginResponse> login(@Valid @RequestBody LoginRequest request) {
        AdminUser user = authService.login(request);
        if (user != null) {
            String token = jwtUtil.generateToken(user.getUsername());
            LoginResponse response = new LoginResponse(token, user.getUsername());
            return Result.success(response);
        } else {
            return Result.error("用户名或密码错误");
        }
    }
}
