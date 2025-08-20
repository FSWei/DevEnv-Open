package com.devenv.dto;

import lombok.Data;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import jakarta.validation.constraints.Pattern;

/**
 * 用户注册请求DTO
 * <p>
 * 用于接收用户注册时提交的数据，包含数据验证规则
 * </p>
 * 
 * @author DevEnv OpenSource Team
 * @version 1.0.0
 * @since 1.0.0
 */
@Data
public class RegisterRequest {
    
    @NotBlank(message = "用户名不能为空")
    @Size(min = 3, max = 50, message = "用户名长度必须在3-50个字符之间")
    @Pattern(regexp = "^[a-zA-Z0-9_-]+$", message = "用户名只能包含字母、数字、下划线和横线")
    private String username;
    
    @NotBlank(message = "邮箱不能为空")
    @Email(message = "邮箱格式不正确")
    private String email;
    
    @NotBlank(message = "密码不能为空")
    @Size(min = 6, max = 50, message = "密码长度必须在6-50个字符之间")
    @Pattern(regexp = "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)[a-zA-Z\\d@$!%*?&]{6,}$", 
             message = "密码必须包含大写字母、小写字母和数字")
    private String password;
    
    @NotBlank(message = "确认密码不能为空")
    private String confirmPassword;
    
    @Size(max = 50, message = "昵称长度不能超过50个字符")
    private String nickname;

    /**
     * 验证两次密码是否一致
     */
    public boolean isPasswordMatch() {
        return password != null && password.equals(confirmPassword);
    }

    /**
     * 获取用户名的小写形式（用于唯一性检查）
     */
    public String getUsernameLowerCase() {
        return username != null ? username.toLowerCase() : null;
    }

    /**
     * 获取邮箱的小写形式（用于唯一性检查）
     */
    public String getEmailLowerCase() {
        return email != null ? email.toLowerCase() : null;
    }

    /**
     * 获取最终的昵称（如果未设置则使用用户名）
     */
    public String getFinalNickname() {
        return nickname != null && !nickname.trim().isEmpty() ? nickname.trim() : username;
    }
}
