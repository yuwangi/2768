package com.employee.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.employee.dto.LoginRequest;
import com.employee.entity.AdminUser;
import com.employee.mapper.AdminUserMapper;
import com.employee.utils.PasswordUtil;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
@lombok.extern.slf4j.Slf4j
public class AuthService {
    private final AdminUserMapper adminUserMapper;
    
    public AdminUser login(LoginRequest request) {
        log.info("尝试登录用户: {}", request.getUsername());
        
        LambdaQueryWrapper<AdminUser> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(AdminUser::getUsername, request.getUsername());
        
        AdminUser user = adminUserMapper.selectOne(wrapper);
        
        if (user == null) {
            log.warn("用户不存在: {}", request.getUsername());
            return null;
        }
        
        if (PasswordUtil.matches(request.getPassword(), user.getPassword())) {
            return user;
        }
        
        return null;
    }
}
