# SSM框架整合详细过程与代码实现

## 一、整合过程概述

本文档详细记录了如何将一个纯MyBatis项目扩展为完整的SSM（Spring + Spring MVC + MyBatis）框架项目。

### 整合步骤总览：
1. ✅ 更新Maven依赖配置
2. ✅ 修改项目打包方式
3. ✅ 创建Spring核心配置文件
4. ✅ 创建Spring MVC配置文件
5. ✅ 创建Web应用配置文件
6. ✅ 创建数据库配置文件
7. ✅ 实现三层架构（Controller-Service-Mapper）
8. ✅ 添加统一响应和异常处理
9. ✅ 创建前端页面
10. ✅ 测试验证

---

## 二、详细实现步骤

### 步骤1：更新pom.xml配置

#### 1.1 修改打包方式
```xml
<packaging>war</packaging>
```

#### 1.2 添加版本属性
```xml
<properties>
    <maven.compiler.source>21</maven.compiler.source>
    <maven.compiler.target>21</maven.compiler.target>
    <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
    <spring.version>5.3.30</spring.version>
    <mybatis.version>3.5.16</mybatis.version>
    <mybatis-spring.version>2.1.2</mybatis-spring.version>
</properties>
```

#### 1.3 添加Spring框架依赖
```xml
<!-- Spring核心依赖 -->
<dependency>
    <groupId>org.springframework</groupId>
    <artifactId>spring-context</artifactId>
    <version>${spring.version}</version>
</dependency>
<dependency>
    <groupId>org.springframework</groupId>
    <artifactId>spring-beans</artifactId>
    <version>${spring.version}</version>
</dependency>
<dependency>
    <groupId>org.springframework</groupId>
    <artifactId>spring-core</artifactId>
    <version>${spring.version}</version>
</dependency>
<dependency>
    <groupId>org.springframework</groupId>
    <artifactId>spring-aop</artifactId>
    <version>${spring.version}</version>
</dependency>
```

#### 1.4 添加Spring MVC依赖
```xml
<dependency>
    <groupId>org.springframework</groupId>
    <artifactId>spring-web</artifactId>
    <version>${spring.version}</version>
</dependency>
<dependency>
    <groupId>org.springframework</groupId>
    <artifactId>spring-webmvc</artifactId>
    <version>${spring.version}</version>
</dependency>
```

#### 1.5 添加Spring-MyBatis整合依赖
```xml
<dependency>
    <groupId>org.mybatis</groupId>
    <artifactId>mybatis-spring</artifactId>
    <version>${mybatis-spring.version}</version>
</dependency>
```

#### 1.6 添加数据库连接池Druid
```xml
<dependency>
    <groupId>com.alibaba</groupId>
    <artifactId>druid</artifactId>
    <version>1.2.20</version>
</dependency>
```

#### 1.7 添加JSON处理Jackson
```xml
<dependency>
    <groupId>com.fasterxml.jackson.core</groupId>
    <artifactId>jackson-databind</artifactId>
    <version>2.15.3</version>
</dependency>
```

#### 1.8 添加Servlet和JSP依赖
```xml
<dependency>
    <groupId>javax.servlet</groupId>
    <artifactId>javax.servlet-api</artifactId>
    <version>4.0.1</version>
    <scope>provided</scope>
</dependency>
<dependency>
    <groupId>javax.servlet.jsp</groupId>
    <artifactId>javax.servlet.jsp-api</artifactId>
    <version>2.3.3</version>
    <scope>provided</scope>
</dependency>
```

---

### 步骤2：创建Spring核心配置文件

**文件路径：** `src/main/resources/spring/applicationContext.xml`

#### 2.1 配置数据源
```xml
<!-- 加载jdbc.properties配置文件 -->
<context:property-placeholder location="classpath:jdbc.properties"/>

<!-- 配置Druid数据源 -->
<bean id="dataSource" class="com.alibaba.druid.pool.DruidDataSource" destroy-method="close">
    <property name="driverClassName" value="${jdbc.driver}"/>
    <property name="url" value="${jdbc.url}"/>
    <property name="username" value="${jdbc.username}"/>
    <property name="password" value="${jdbc.password}"/>
    <property name="initialSize" value="${jdbc.initialSize}"/>
    <property name="maxActive" value="${jdbc.maxActive}"/>
    <property name="minIdle" value="${jdbc.minIdle}"/>
    <!-- 其他连接池配置... -->
</bean>
```

**关键点说明：**
- 使用`<context:property-placeholder>`加载外部配置文件
- Druid连接池提供更好的性能和监控功能
- 配置连接池参数以优化数据库连接管理

#### 2.2 配置SqlSessionFactory
```xml
<bean id="sqlSessionFactory" class="org.mybatis.spring.SqlSessionFactoryBean">
    <!-- 指定数据源 -->
    <property name="dataSource" ref="dataSource"/>
    <!-- 指定MyBatis核心配置文件 -->
    <property name="configLocation" value="classpath:mybatis-config.xml"/>
    <!-- 指定实体类所在包，配置别名 -->
    <property name="typeAliasesPackage" value="com.Mybatis.pojo"/>
    <!-- 指定Mapper映射文件的位置 -->
    <property name="mapperLocations" value="classpath:com/Mybatis/mapper/*.xml"/>
</bean>
```

**关键点说明：**
- `SqlSessionFactoryBean`是Spring整合MyBatis的核心类
- 自动配置别名，简化Mapper XML中的类型引用
- 支持通配符批量加载Mapper映射文件

#### 2.3 配置Mapper扫描器
```xml
<bean class="org.mybatis.spring.mapper.MapperScannerConfigurer">
    <property name="basePackage" value="com.Mybatis.mapper"/>
    <property name="sqlSessionFactoryBeanName" value="sqlSessionFactory"/>
</bean>
```

**关键点说明：**
- 自动扫描Mapper接口并生成代理实现
- 无需手动创建SqlSession
- 支持Spring的依赖注入

#### 2.4 配置事务管理
```xml
<!-- 配置事务管理器 -->
<bean id="transactionManager" 
      class="org.springframework.jdbc.datasource.DataSourceTransactionManager">
    <property name="dataSource" ref="dataSource"/>
</bean>

<!-- 开启事务注解驱动 -->
<tx:annotation-driven transaction-manager="transactionManager"/>
```

**关键点说明：**
- 使用`@Transactional`注解即可实现事务管理
- 支持声明式事务，简化事务控制代码
- 自动处理事务的提交和回滚

#### 2.5 配置组件扫描
```xml
<context:component-scan base-package="com.Mybatis">
    <!-- 排除Controller注解，Controller由SpringMVC扫描 -->
    <context:exclude-filter type="annotation" 
                            expression="org.springframework.stereotype.Controller"/>
</context:component-scan>
```

---

### 步骤3：创建Spring MVC配置文件

**文件路径：** `src/main/resources/spring/spring-mvc.xml`

#### 3.1 配置Controller扫描
```xml
<context:component-scan base-package="com.Mybatis.controller" 
                        use-default-filters="false">
    <context:include-filter type="annotation" 
                           expression="org.springframework.stereotype.Controller"/>
</context:component-scan>
```

#### 3.2 配置注解驱动和消息转换器
```xml
<mvc:annotation-driven>
    <mvc:message-converters>
        <!-- 字符串消息转换器 -->
        <bean class="org.springframework.http.converter.StringHttpMessageConverter">
            <property name="supportedMediaTypes">
                <list>
                    <value>text/plain;charset=UTF-8</value>
                    <value>text/html;charset=UTF-8</value>
                </list>
            </property>
        </bean>
        <!-- JSON消息转换器 -->
        <bean class="org.springframework.http.converter.json.MappingJackson2HttpMessageConverter">
            <property name="supportedMediaTypes">
                <list>
                    <value>application/json;charset=UTF-8</value>
                </list>
            </property>
        </bean>
    </mvc:message-converters>
</mvc:annotation-driven>
```

**关键点说明：**
- 自动注册处理器映射器和处理器适配器
- 支持`@RequestMapping`、`@RequestBody`、`@ResponseBody`等注解
- 自动将Java对象转换为JSON格式

#### 3.3 配置视图解析器
```xml
<bean class="org.springframework.web.servlet.view.InternalResourceViewResolver">
    <property name="prefix" value="/WEB-INF/views/"/>
    <property name="suffix" value=".jsp"/>
</bean>
```

#### 3.4 配置静态资源访问
```xml
<!-- 使用默认Servlet处理静态资源 -->
<mvc:default-servlet-handler/>

<!-- 显式配置静态资源映射 -->
<mvc:resources mapping="/static/**" location="/static/"/>
<mvc:resources mapping="/css/**" location="/static/css/"/>
<mvc:resources mapping="/js/**" location="/static/js/"/>
<mvc:resources mapping="/images/**" location="/static/images/"/>
```

---

### 步骤4：创建Web应用配置文件

**文件路径：** `src/main/webapp/WEB-INF/web.xml`

#### 4.1 配置Spring容器监听器
```xml
<!-- 配置Spring容器的配置文件位置 -->
<context-param>
    <param-name>contextConfigLocation</param-name>
    <param-value>classpath:spring/applicationContext.xml</param-value>
</context-param>

<!-- 配置Spring容器的监听器 -->
<listener>
    <listener-class>org.springframework.web.context.ContextLoaderListener</listener-class>
</listener>
```

**作用：**
- 在Web应用启动时加载Spring容器
- 初始化Service层和Mapper层的Bean

#### 4.2 配置字符编码过滤器
```xml
<filter>
    <filter-name>characterEncodingFilter</filter-name>
    <filter-class>org.springframework.web.filter.CharacterEncodingFilter</filter-class>
    <init-param>
        <param-name>encoding</param-name>
        <param-value>UTF-8</param-value>
    </init-param>
    <init-param>
        <param-name>forceEncoding</param-name>
        <param-value>true</param-value>
    </init-param>
</filter>
<filter-mapping>
    <filter-name>characterEncodingFilter</filter-name>
    <url-pattern>/*</url-pattern>
</filter-mapping>
```

**作用：**
- 解决POST请求中文乱码问题
- 统一设置请求和响应的字符编码为UTF-8

#### 4.3 配置前端控制器DispatcherServlet
```xml
<servlet>
    <servlet-name>dispatcherServlet</servlet-name>
    <servlet-class>org.springframework.web.servlet.DispatcherServlet</servlet-class>
    <init-param>
        <param-name>contextConfigLocation</param-name>
        <param-value>classpath:spring/spring-mvc.xml</param-value>
    </init-param>
    <load-on-startup>1</load-on-startup>
</servlet>
<servlet-mapping>
    <servlet-name>dispatcherServlet</servlet-name>
    <url-pattern>/</url-pattern>
</servlet-mapping>
```

**关键点说明：**
- DispatcherServlet是Spring MVC的核心控制器
- `load-on-startup=1`表示随Web应用启动而初始化
- `url-pattern=/`拦截所有请求（除了JSP）

---

### 步骤5：创建数据库配置文件

**文件路径：** `src/main/resources/jdbc.properties`

```properties
# MySQL数据库配置
jdbc.driver=com.mysql.cj.jdbc.Driver
jdbc.url=jdbc:mysql://localhost:3307/mybatis_demo?useSSL=false&useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Shanghai
jdbc.username=root
jdbc.password=39725135Lr

# Druid连接池配置
jdbc.initialSize=5
jdbc.maxActive=20
jdbc.minIdle=5
jdbc.maxWait=60000
jdbc.timeBetweenEvictionRunsMillis=60000
jdbc.minEvictableIdleTimeMillis=300000
jdbc.validationQuery=SELECT 1
jdbc.testWhileIdle=true
jdbc.testOnBorrow=false
jdbc.testOnReturn=false
```

---

### 步骤6：实现三层架构

#### 6.1 创建统一响应结果类

**文件路径：** `src/main/java/com/Mybatis/common/Result.java`

```java
public class Result<T> implements Serializable {
    private Integer code;      // 响应状态码
    private String message;    // 响应消息
    private T data;           // 响应数据
    private Long timestamp;   // 时间戳

    // 成功响应
    public static <T> Result<T> success(T data) {
        return new Result<>(200, "操作成功", data);
    }

    // 失败响应
    public static <T> Result<T> error(String message) {
        return new Result<>(500, message);
    }
    
    // 构造方法、getter/setter省略...
}
```

**设计思路：**
- 统一所有接口的返回格式
- 便于前端统一处理响应结果
- 使用泛型支持不同类型的数据

#### 6.2 创建业务异常类

**文件路径：** `src/main/java/com/Mybatis/exception/BusinessException.java`

```java
public class BusinessException extends RuntimeException {
    private Integer code;
    private String message;

    public BusinessException(String message) {
        super(message);
        this.code = 500;
        this.message = message;
    }

    public BusinessException(Integer code, String message) {
        super(message);
        this.code = code;
        this.message = message;
    }
    
    // getter/setter省略...
}
```

#### 6.3 创建全局异常处理器

**文件路径：** `src/main/java/com/Mybatis/exception/GlobalExceptionHandler.java`

```java
@RestControllerAdvice
public class GlobalExceptionHandler {
    
    private static final Logger logger = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    // 处理业务异常
    @ExceptionHandler(BusinessException.class)
    public Result<Void> handleBusinessException(BusinessException e) {
        logger.error("业务异常: {}", e.getMessage());
        return Result.error(e.getCode(), e.getMessage());
    }

    // 处理所有未捕获的异常
    @ExceptionHandler(Exception.class)
    public Result<Void> handleException(Exception e) {
        logger.error("系统异常", e);
        return Result.error("系统异常，请联系管理员");
    }
}
```

**设计思路：**
- 使用`@RestControllerAdvice`实现全局异常处理
- 统一异常响应格式
- 记录异常日志便于排查问题

#### 6.4 创建Service层

**文件路径：** `src/main/java/com/Mybatis/service/UserService.java`

```java
public interface UserService {
    List<User> selectAll();
    User selectById(Integer id);
    User login(String username, String password);
    boolean addUser(User user);
    boolean updateUser(User user);
    boolean deleteById(Integer id);
}
```

**实现类路径：** `src/main/java/com/Mybatis/service/impl/UserServiceImpl.java`

```java
@Service
@Transactional
public class UserServiceImpl implements UserService {
    
    @Autowired
    private UserMapper userMapper;

    @Override
    public List<User> selectAll() {
        logger.info("查询所有用户");
        return userMapper.selectAll();
    }

    @Override
    public User selectById(Integer id) {
        if (id == null || id <= 0) {
            throw new BusinessException("用户ID不能为空或小于等于0");
        }
        User user = userMapper.selectById(id);
        if (user == null) {
            throw new BusinessException("用户不存在");
        }
        return user;
    }
    
    // 其他方法实现...
}
```

**设计要点：**
- 使用`@Service`注解标识为服务层组件
- 使用`@Transactional`开启事务管理
- 使用`@Autowired`自动注入Mapper
- 添加业务逻辑验证和异常处理

#### 6.5 创建Controller层

**文件路径：** `src/main/java/com/Mybatis/controller/UserController.java`

```java
@RestController
@RequestMapping("/user")
public class UserController {
    
    @Autowired
    private UserService userService;

    // 查询所有用户
    @GetMapping("/list")
    public Result<List<User>> getAllUsers() {
        List<User> users = userService.selectAll();
        return Result.success(users);
    }

    // 根据ID查询用户
    @GetMapping("/{id}")
    public Result<User> getUserById(@PathVariable Integer id) {
        User user = userService.selectById(id);
        return Result.success(user);
    }

    // 用户登录
    @PostMapping("/login")
    public Result<User> login(@RequestBody User loginUser, HttpSession session) {
        User user = userService.login(loginUser.getUsername(), loginUser.getPassword());
        session.setAttribute("user", user);
        user.setPassword(null);  // 不返回密码
        return Result.success("登录成功", user);
    }

    // 添加用户
    @PostMapping
    public Result<Void> addUser(@RequestBody User user) {
        boolean success = userService.addUser(user);
        return success ? Result.success() : Result.error("添加用户失败");
    }
    
    // 其他方法...
}
```

**设计要点：**
- 使用`@RestController`自动将返回值转换为JSON
- 使用`@RequestMapping`定义统一的请求路径前缀
- 使用`@GetMapping`、`@PostMapping`等简化HTTP方法映射
- 使用`@PathVariable`获取路径参数
- 使用`@RequestBody`接收JSON请求体
- 使用`@RequestParam`接收查询参数

---

### 步骤7：创建前端页面

**文件路径：** `src/main/webapp/index.jsp`

创建一个美观的首页，展示项目信息和API接口列表。

```jsp
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>SSM框架整合示例</title>
</head>
<body>
    <div class="container">
        <h1>🎉 SSM框架整合成功!</h1>
        <!-- 显示框架信息和API列表 -->
    </div>
</body>
</html>
```

---

## 三、请求处理流程

### 完整的请求-响应流程：

```
客户端请求
    ↓
字符编码过滤器 (CharacterEncodingFilter)
    ↓
前端控制器 (DispatcherServlet)
    ↓
处理器映射器 (HandlerMapping) - 根据@RequestMapping查找Handler
    ↓
处理器适配器 (HandlerAdapter) - 调用Handler方法
    ↓
Controller层 - 处理请求
    ↓
Service层 - 业务逻辑处理
    ↓
Mapper层 - 数据访问
    ↓
MyBatis执行SQL
    ↓
返回结果给Service
    ↓
返回结果给Controller
    ↓
消息转换器 (MessageConverter) - 将对象转换为JSON
    ↓
响应给客户端
```

---

## 四、配置文件加载顺序

1. **Web容器启动**
2. **加载web.xml**
3. **创建Spring根容器**
   - 加载`applicationContext.xml`
   - 初始化Service、Mapper等Bean
4. **创建DispatcherServlet**
   - 加载`spring-mvc.xml`
   - 初始化Controller等Bean
5. **Web应用启动完成**

---

## 五、核心注解说明

### Spring注解：
- `@Component` - 通用组件
- `@Service` - 服务层组件
- `@Repository` - 数据访问层组件
- `@Autowired` - 自动装配
- `@Transactional` - 事务控制

### Spring MVC注解：
- `@Controller` - 控制器（返回视图）
- `@RestController` - RESTful控制器（返回JSON）
- `@RequestMapping` - 请求映射
- `@GetMapping` - GET请求映射
- `@PostMapping` - POST请求映射
- `@PutMapping` - PUT请求映射
- `@DeleteMapping` - DELETE请求映射
- `@PathVariable` - 路径变量
- `@RequestParam` - 请求参数
- `@RequestBody` - 请求体（JSON）
- `@ResponseBody` - 响应体（JSON）

---

## 六、测试验证

### 6.1 编译项目
```bash
mvn clean compile
```

### 6.2 打包项目
```bash
mvn clean package
```

### 6.3 运行项目
```bash
mvn tomcat7:run
```

### 6.4 访问测试
- 首页：http://localhost:8081/
- API测试：http://localhost:8081/brand/list

---

## 七、常见问题和解决方案

### 问题1：404错误
**原因：** URL映射配置错误或Controller路径不正确

**解决方案：**
1. 检查`@RequestMapping`路径是否正确
2. 检查web.xml中的url-pattern配置
3. 确认Controller类上有`@Controller`或`@RestController`注解

### 问题2：500错误
**原因：** Spring配置错误或代码异常

**解决方案：**
1. 查看控制台日志
2. 检查数据库连接配置
3. 检查Spring配置文件是否正确

### 问题3：中文乱码
**原因：** 字符编码配置不正确

**解决方案：**
1. 确保字符编码过滤器配置正确
2. 确保数据库编码为utf8mb4
3. 确保JSP页面设置正确的字符编码

### 问题4：Bean注入失败
**原因：** 组件扫描路径配置错误

**解决方案：**
1. 检查`<context:component-scan>`的base-package配置
2. 确认类上有正确的注解（@Service、@Controller等）
3. 检查Spring配置文件是否被正确加载

---

## 八、项目优势和特点

### 1. 清晰的三层架构
- **Controller层** - 负责接收请求和返回响应
- **Service层** - 负责业务逻辑处理
- **Mapper层** - 负责数据访问

### 2. 统一的响应格式
所有接口返回统一的`Result<T>`对象，包含：
- code - 状态码
- message - 消息
- data - 数据
- timestamp - 时间戳

### 3. 完善的异常处理
- 全局异常处理器统一处理异常
- 自定义业务异常类
- 详细的日志记录

### 4. RESTful API设计
- 遵循REST规范
- 使用不同HTTP方法表示不同操作
- 语义化的URL设计

### 5. 声明式事务管理
- 使用`@Transactional`注解
- 自动处理事务提交和回滚
- 支持事务传播和隔离级别配置

---

## 九、进一步优化建议

1. **添加参数校验** - 使用Hibernate Validator
2. **实现分页功能** - 使用PageHelper插件
3. **整合Redis缓存** - 提高查询性能
4. **添加拦截器** - 实现登录验证和权限控制
5. **整合Swagger** - 自动生成API文档
6. **前后端分离** - 使用Vue.js或React
7. **添加单元测试** - 提高代码质量

---

**文档版本：** V1.0  
**最后更新：** 2024年12月16日  
**作者：** 任政行
