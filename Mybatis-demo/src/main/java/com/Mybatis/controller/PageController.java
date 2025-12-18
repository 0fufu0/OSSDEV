package com.Mybatis.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

/**
 * 页面导航控制器
 * 负责返回 JSP 视图名称
 */
@Controller
public class PageController {

    /**
     * 登录页面
     * 访问路径: /login/page
     */
    @GetMapping("/login/page")
    public String loginPage() {
        return "login"; // 解析为 /WEB-INF/views/login.jsp
    }

    /**
     * 品牌管理页面
     * 访问路径: /brand/page
     */
    @GetMapping("/brand/page")
    public String brandPage() {
        return "brand"; // 解析为 /WEB-INF/views/brand.jsp
    }

    /**
     * 用户管理页面
     * 访问路径: /user/page
     */
    @GetMapping("/user/page")
    public String userPage() {
        return "user"; // 解析为 /WEB-INF/views/user.jsp
    }
}
