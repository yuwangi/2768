package com.employee.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.employee.dto.EmployeeRequest;
import com.employee.entity.Employee;
import com.employee.mapper.EmployeeMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

@Service
@RequiredArgsConstructor
public class EmployeeService {
    private final EmployeeMapper employeeMapper;
    
    public IPage<Employee> getEmployeeList(Integer page, Integer size, String keyword) {
        Page<Employee> pageParam = new Page<>(page, size);
        LambdaQueryWrapper<Employee> wrapper = new LambdaQueryWrapper<>();
        
        if (StringUtils.hasText(keyword)) {
            wrapper.and(w -> w.like(Employee::getName, keyword)
                             .or().like(Employee::getEmail, keyword)
                             .or().like(Employee::getPhone, keyword)
                             .or().like(Employee::getDepartment, keyword)
                             .or().like(Employee::getPosition, keyword));
        }
        
        wrapper.orderByDesc(Employee::getCreatedAt);
        return employeeMapper.selectPage(pageParam, wrapper);
    }
    
    public Employee getEmployeeById(Long id) {
        return employeeMapper.selectById(id);
    }
    
    public void createEmployee(EmployeeRequest request) {
        // 校验邮箱唯一性
        LambdaQueryWrapper<Employee> emailWrapper = new LambdaQueryWrapper<>();
        emailWrapper.eq(Employee::getEmail, request.getEmail());
        if (employeeMapper.selectCount(emailWrapper) > 0) {
            throw new IllegalArgumentException("邮箱已存在");
        }
        
        // 校验手机号唯一性
        LambdaQueryWrapper<Employee> phoneWrapper = new LambdaQueryWrapper<>();
        phoneWrapper.eq(Employee::getPhone, request.getPhone());
        if (employeeMapper.selectCount(phoneWrapper) > 0) {
            throw new IllegalArgumentException("手机号已存在");
        }
        
        Employee employee = new Employee();
        BeanUtils.copyProperties(request, employee);
        if (employee.getStatus() == null) {
            employee.setStatus(1);
        }
        employeeMapper.insert(employee);
    }
    
    public void updateEmployee(Long id, EmployeeRequest request) {
        // 校验邮箱唯一性(排除自己)
        LambdaQueryWrapper<Employee> emailWrapper = new LambdaQueryWrapper<>();
        emailWrapper.eq(Employee::getEmail, request.getEmail())
                   .ne(Employee::getId, id);
        if (employeeMapper.selectCount(emailWrapper) > 0) {
            throw new IllegalArgumentException("邮箱已被其他员工使用");
        }
        
        // 校验手机号唯一性(排除自己)
        LambdaQueryWrapper<Employee> phoneWrapper = new LambdaQueryWrapper<>();
        phoneWrapper.eq(Employee::getPhone, request.getPhone())
                   .ne(Employee::getId, id);
        if (employeeMapper.selectCount(phoneWrapper) > 0) {
            throw new IllegalArgumentException("手机号已被其他员工使用");
        }
        
        Employee employee = new Employee();
        employee.setId(id);
        BeanUtils.copyProperties(request, employee);
        employeeMapper.updateById(employee);
    }
    
    public void deleteEmployee(Long id) {
        employeeMapper.deleteById(id);
    }
}
