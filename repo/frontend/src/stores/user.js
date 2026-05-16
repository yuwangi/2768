import { defineStore } from 'pinia'
import { ref } from 'vue'

export const useUserStore = defineStore('user', () => {
  // 从localStorage初始化状态
  const token = ref(localStorage.getItem('token') || '')
  const username = ref(localStorage.getItem('username') || '')
  const isLoggedIn = ref(!!token.value)

  const login = (loginToken, loginUsername) => {
    token.value = loginToken
    username.value = loginUsername
    isLoggedIn.value = true
    
    // 保存到localStorage
    localStorage.setItem('token', loginToken)
    localStorage.setItem('username', loginUsername)
  }

  const logout = () => {
    token.value = ''
    username.value = ''
    isLoggedIn.value = false
    
    // 清除localStorage
    localStorage.removeItem('token')
    localStorage.removeItem('username')
  }

  const getToken = () => {
    return token.value
  }

  return {
    token,
    isLoggedIn,
    username,
    login,
    logout,
    getToken
  }
})
