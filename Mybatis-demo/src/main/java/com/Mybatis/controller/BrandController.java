package com.Mybatis.controller;

import com.Mybatis.common.Result;
import com.Mybatis.pojo.Brand;
import com.Mybatis.pojo.User;
import com.Mybatis.service.BrandService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 品牌Controller
 * 处理品牌相关的HTTP请求
 */
@RestController
@RequestMapping("/brand")
public class BrandController {

    private static final Logger logger = LoggerFactory.getLogger(BrandController.class);

    @Autowired
    private BrandService brandService;

    /**
     * 查询所有品牌（根据当前登录用户权限过滤）
     * GET /brand/list
     */
    @GetMapping("/list")
    public Result<List<Brand>> getAllBrands(HttpSession session) {
        logger.info("接收到查询所有品牌的请求");
        User currentUser = (User) session.getAttribute("user");
        if (currentUser == null) {
            return Result.error(401, "请先登录");
        }
        List<Brand> brands = brandService.selectAllByPermission(currentUser);
        return Result.success(brands);
    }

    /**
     * 根据ID查询品牌
     * GET /brand/{id}
     */
    @GetMapping("/{id}")
    public Result<Brand> getBrandById(@PathVariable Integer id) {
        logger.info("接收到查询品牌的请求, id: {}", id);
        Brand brand = brandService.selectById(id);
        return Result.success(brand);
    }

    /**
     * 多条件动态查询品牌
     * GET /brand/search
     * 参数: status, companyName, brandName
     */
    @GetMapping("/search")
    public Result<List<Brand>> searchBrands(
            @RequestParam(required = false) Integer status,
            @RequestParam(required = false) String companyName,
            @RequestParam(required = false) String brandName) {
        
        logger.info("接收到多条件查询品牌的请求, status: {}, companyName: {}, brandName: {}", 
                    status, companyName, brandName);
        
        Map<String, Object> params = new HashMap<>();
        if (status != null) {
            params.put("status", status);
        }
        if (companyName != null && !companyName.trim().isEmpty()) {
            params.put("companyName", companyName);
        }
        if (brandName != null && !brandName.trim().isEmpty()) {
            params.put("brandName", brandName);
        }
        
        List<Brand> brands = brandService.selectByCondition(params);
        return Result.success(brands);
    }

    /**
     * 单条件动态查询品牌
     * POST /brand/searchSingle
     * 请求体: Brand对象的JSON
     */
    @PostMapping("/searchSingle")
    public Result<List<Brand>> searchBrandsSingle(@RequestBody Brand brand) {
        logger.info("接收到单条件查询品牌的请求, brand: {}", brand);
        List<Brand> brands = brandService.selectByConditionSingle(brand);
        return Result.success(brands);
    }

    /**
     * 添加品牌
     * POST /brand
     * 请求体: Brand对象的JSON
     */
    @PostMapping
    public Result<Void> addBrand(@RequestBody Brand brand) {
        logger.info("接收到添加品牌的请求, brandName: {}", brand.getBrandName());
        boolean success = brandService.addBrand(brand);
        if (success) {
            return Result.success("添加品牌成功", null);
        }
        return Result.error("添加品牌失败");
    }

    /**
     * 更新品牌信息（需要权限检查）
     * PUT /brand
     * 请求体: Brand对象的JSON
     */
    @PutMapping
    public Result<Void> updateBrand(@RequestBody Brand brand, HttpSession session) {
        User currentUser = (User) session.getAttribute("user");
        if (currentUser == null) {
            return Result.error(401, "请先登录");
        }
        
        // 检查权限
        if (!brandService.hasPermissionToOperate(currentUser, brand.getId())) {
            return Result.error(403, "没有权限操作该品牌");
        }
        
        logger.info("接收到更新品牌的请求, id: {}", brand.getId());
        int rows = brandService.updateBrand(brand);
        if (rows > 0) {
            return Result.success("更新品牌成功", null);
        }
        return Result.error("更新品牌失败");
    }

    /**
     * 删除品牌（需要权限检查）
     * DELETE /brand/{id}
     */
    @DeleteMapping("/{id}")
    public Result<Void> deleteBrand(@PathVariable Integer id, HttpSession session) {
        User currentUser = (User) session.getAttribute("user");
        if (currentUser == null) {
            return Result.error(401, "请先登录");
        }
        
        // 检查权限
        if (!brandService.hasPermissionToOperate(currentUser, id)) {
            return Result.error(403, "没有权限删除该品牌");
        }
        
        logger.info("接收到删除品牌的请求, id: {}", id);
        boolean success = brandService.deleteById(id);
        if (success) {
            return Result.success("删除品牌成功", null);
        }
        return Result.error("删除品牌失败");
    }

    /**
     * 批量删除品牌
     * DELETE /brand/batch
     * 请求体: [1, 2, 3]
     */
    @DeleteMapping("/batch")
    public Result<Void> deleteBrandsBatch(@RequestBody int[] ids) {
        logger.info("接收到批量删除品牌的请求, 数量: {}", ids.length);
        boolean success = brandService.deleteByIds(ids);
        if (success) {
            return Result.success("批量删除品牌成功", null);
        }
        return Result.error("批量删除品牌失败");
    }
}
