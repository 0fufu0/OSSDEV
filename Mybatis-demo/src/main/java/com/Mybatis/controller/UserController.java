package com.Mybatis.controller;

import com.Mybatis.common.Result;
import com.Mybatis.pojo.User;
import com.Mybatis.service.UserService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpSession;
import java.util.List;

/**
 * 用户Controller
 * 处理用户相关的HTTP请求
 */
@RestController
@RequestMapping("/user")
public class UserController {

    private static final Logger logger = LoggerFactory.getLogger(UserController.class);

    @Autowired
    private UserService userService;

    /**
     * 查询所有用户（根据当前登录用户权限过滤）
     * GET /user/list
     */
    @GetMapping("/list")
    public Result<List<User>> getAllUsers(HttpSession session) {
        logger.info("接收到查询所有用户的请求");
        User currentUser = (User) session.getAttribute("user");
        if (currentUser == null) {
            return Result.error(401, "请先登录");
        }
        List<User> users = userService.selectAllByPermission(currentUser);
        // 不返回密码
        for (User u : users) {
            u.setPassword(null);
        }
        return Result.success(users);
    }

    /**
     * 根据ID查询用户
     * GET /user/{id}
     */
    @GetMapping("/{id}")
    public Result<User> getUserById(@PathVariable Integer id) {
        logger.info("接收到查询用户的请求, id: {}", id);
        User user = userService.selectById(id);
        return Result.success(user);
    }

    /**
     * 用户登录
     * POST /user/login
     * 请求体: {"username": "xxx", "password": "xxx"}
     */
    @PostMapping("/login")
    public Result<User> login(@RequestBody User loginUser, HttpSession session) {
        logger.info("接收到用户登录请求, username: {}", loginUser.getUsername());
        User user = userService.login(loginUser.getUsername(), loginUser.getPassword());
        // 将用户信息存入Session
        session.setAttribute("user", user);
        // 不返回密码信息
        user.setPassword(null);
        return Result.success("登录成功", user);
    }

    /**
     * 用户登出
     * POST /user/logout
     */
    @PostMapping("/logout")
    public Result<Void> logout(HttpSession session) {
        logger.info("接收到用户登出请求");
        session.removeAttribute("user");
        session.invalidate();
        return Result.success("登出成功", null);
    }

    /**
     * 添加用户（需要传入 brandId）
     * POST /user
     * 请求体: User对象的JSON + brandId
     */
    @PostMapping
    public Result<Void> addUser(@RequestBody java.util.Map<String, Object> params, HttpSession session) {
        User currentUser = (User) session.getAttribute("user");
        if (currentUser == null) {
            return Result.error(401, "请先登录");
        }
        
        // 从 params 中解析用户信息和 brandId
        User user = new User();
        user.setUsername((String) params.get("username"));
        user.setPassword((String) params.get("password"));
        user.setGender((String) params.get("gender"));
        user.setAddr((String) params.get("addr"));
        
        Integer permission = null;
        if (params.get("permission") != null) {
            permission = Integer.parseInt(params.get("permission").toString());
            user.setPermission(permission);
        }
        
        Integer brandId = null;
        if (params.get("brandId") != null) {
            brandId = Integer.parseInt(params.get("brandId").toString());
        }
        
        logger.info("接收到添加用户的请求, username: {}, brandId: {}", user.getUsername(), brandId);
        boolean success = userService.addUser(user, brandId);
        if (success) {
            return Result.success("添加用户成功", null);
        }
        return Result.error("添加用户失败");
    }

    /**
     * 更新用户信息（需要权限检查）
     * PUT /user
     * 请求体: User对象的JSON
     */
    @PutMapping
    public Result<Void> updateUser(@RequestBody User user, HttpSession session) {
        User currentUser = (User) session.getAttribute("user");
        if (currentUser == null) {
            return Result.error(401, "请先登录");
        }
        
        // 检查权限
        if (!userService.hasPermissionToOperate(currentUser, user.getId())) {
            return Result.error(403, "没有权限操作该用户");
        }
        
        logger.info("接收到更新用户的请求, id: {}", user.getId());
        boolean success = userService.updateUser(user);
        if (success) {
            return Result.success("更新用户成功", null);
        }
        return Result.error("更新用户失败");
    }

    /**
     * 删除用户（需要权限检查）
     * DELETE /user/{id}
     */
    @DeleteMapping("/{id}")
    public Result<Void> deleteUser(@PathVariable Integer id, HttpSession session) {
        User currentUser = (User) session.getAttribute("user");
        if (currentUser == null) {
            return Result.error(401, "请先登录");
        }
        
        // 检查权限
        if (!userService.hasPermissionToOperate(currentUser, id)) {
            return Result.error(403, "没有权限删除该用户");
        }
        
        logger.info("接收到删除用户的请求, id: {}", id);
        boolean success = userService.deleteById(id);
        if (success) {
            return Result.success("删除用户成功", null);
        }
        return Result.error("删除用户失败");
    }

    /**
     * 获取当前登录用户信息
     * GET /user/current
     */
    @GetMapping("/current")
    public Result<User> getCurrentUser(HttpSession session) {
        User user = (User) session.getAttribute("user");
        if (user == null) {
            return Result.error(401, "未登录");
        }
        // 不返回密码信息
        user.setPassword(null);
        return Result.success(user);
    }
}
