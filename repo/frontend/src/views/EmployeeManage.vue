<template>
  <div class="employee-container">
    <!-- 顶部导航栏 -->
    <div class="header">
      <h1 class="header-title">员工管理系统</h1>
      <div class="header-user">
        <span class="username">{{ userStore.username }}</span>
        <a-button @click="handleLogout" type="text">退出登录</a-button>
      </div>
    </div>

    <!-- 主内容区 -->
    <div class="main-content">
      <a-card :bordered="false" class="content-card">
        <!-- 操作栏 -->
        <div class="toolbar">
          <a-input-search
            v-model:value="searchKeyword"
            placeholder="搜索员工姓名、邮箱、手机号、部门或职位"
            style="width: 360px"
            @search="handleSearch"
            enter-button
            allow-clear
          />
          <a-button type="primary" @click="handleAdd" :icon="h(PlusOutlined)">
            新增员工
          </a-button>
        </div>

        <!-- 员工表格 -->
        <a-table
          :columns="columns"
          :data-source="employeeList"
          :loading="loading"
          :pagination="pagination"
          @change="handleTableChange"
          row-key="id"
          class="employee-table"
        >
          <template #bodyCell="{ column, record }">
            <template v-if="column.key === 'status'">
              <a-tag :color="record.status === 1 ? 'success' : 'default'">
                {{ record.status === 1 ? '在职' : '离职' }}
              </a-tag>
            </template>
            <template v-else-if="column.key === 'action'">
              <a-space>
                <a-button type="link" @click="handleEdit(record)" :icon="h(EditOutlined)">
                  编辑
                </a-button>
                <a-button type="link" danger @click="handleDelete(record)" :icon="h(DeleteOutlined)">
                  删除
                </a-button>
              </a-space>
            </template>
          </template>
        </a-table>
      </a-card>
    </div>

    <!-- 新增/编辑对话框 -->
    <a-modal
      v-model:open="modalVisible"
      :title="modalTitle"
      :confirm-loading="modalLoading"
      @ok="handleModalOk"
      @cancel="handleModalCancel"
      width="600px"
      :destroyOnClose="true"
    >
      <a-form
        ref="formRef"
        :model="formState"
        :rules="formRules"
        layout="vertical"
        class="employee-form"
      >
        <a-row :gutter="16">
          <a-col :span="12">
            <a-form-item label="姓名" name="name">
              <a-input v-model:value="formState.name" placeholder="请输入姓名" />
            </a-form-item>
          </a-col>
          <a-col :span="12">
            <a-form-item label="邮箱" name="email">
              <a-input v-model:value="formState.email" placeholder="请输入邮箱" />
            </a-form-item>
          </a-col>
        </a-row>

        <a-row :gutter="16">
          <a-col :span="12">
            <a-form-item label="手机号" name="phone">
              <a-input v-model:value="formState.phone" placeholder="请输入手机号" />
            </a-form-item>
          </a-col>
          <a-col :span="12">
            <a-form-item label="部门" name="department">
              <a-input v-model:value="formState.department" placeholder="请输入部门" />
            </a-form-item>
          </a-col>
        </a-row>

        <a-row :gutter="16">
          <a-col :span="12">
            <a-form-item label="职位" name="position">
              <a-input v-model:value="formState.position" placeholder="请输入职位" />
            </a-form-item>
          </a-col>
          <a-col :span="12">
            <a-form-item label="入职日期" name="hireDate">
              <a-date-picker
                v-model:value="formState.hireDate"
                placeholder="请选择入职日期"
                style="width: 100%"
                format="YYYY-MM-DD"
              />
            </a-form-item>
          </a-col>
        </a-row>

        <a-form-item label="状态" name="status">
          <a-radio-group v-model:value="formState.status">
            <a-radio :value="1">在职</a-radio>
            <a-radio :value="0">离职</a-radio>
          </a-radio-group>
        </a-form-item>
      </a-form>
    </a-modal>
  </div>
</template>

<script setup>
import { h, ref, reactive, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { message, Modal } from 'ant-design-vue'
import { PlusOutlined, EditOutlined, DeleteOutlined } from '@ant-design/icons-vue'
import dayjs from 'dayjs'
import { getEmployeeList, createEmployee, updateEmployee, deleteEmployee } from '@/api/employee'
import { useUserStore } from '@/stores/user'

const router = useRouter()
const userStore = useUserStore()

// 表格相关
const loading = ref(false)
const employeeList = ref([])
const searchKeyword = ref('')
const pagination = reactive({
  current: 1,
  pageSize: 10,
  total: 0,
  showSizeChanger: true,
  showTotal: (total) => `共 ${total} 条记录`
})

const columns = [
  { title: '姓名', dataIndex: 'name', key: 'name', width: 100 },
  { title: '邮箱', dataIndex: 'email', key: 'email', width: 200 },
  { title: '手机号', dataIndex: 'phone', key: 'phone', width: 130 },
  { title: '部门', dataIndex: 'department', key: 'department', width: 120 },
  { title: '职位', dataIndex: 'position', key: 'position', width: 120 },
  { title: '入职日期', dataIndex: 'hireDate', key: 'hireDate', width: 120 },
  { title: '状态', dataIndex: 'status', key: 'status', width: 80 },
  { title: '操作', key: 'action', width: 150, fixed: 'right' }
]

// 对话框相关
const modalVisible = ref(false)
const modalLoading = ref(false)
const modalTitle = ref('')
const isEdit = ref(false)
const editId = ref(null)
const formRef = ref()

const formState = reactive({
  name: '',
  email: '',
  phone: '',
  department: '',
  position: '',
  hireDate: null,
  status: 1
})

const formRules = {
  name: [
    { required: true, message: '请输入姓名', trigger: 'blur' },
    { min: 2, max: 20, message: '姓名长度在2-20个字符之间', trigger: 'blur' }
  ],
  email: [
    { required: true, message: '请输入邮箱', trigger: 'blur' },
    { type: 'email', message: '请输入正确的邮箱格式', trigger: 'blur' }
  ],
  phone: [
    { required: true, message: '请输入手机号', trigger: 'blur' },
    { pattern: /^1[3-9]\d{9}$/, message: '请输入正确的手机号格式', trigger: 'blur' }
  ],
  department: [
    { required: true, message: '请输入部门', trigger: 'blur' }
  ],
  position: [
    { required: true, message: '请输入职位', trigger: 'blur' }
  ],
  hireDate: [
    { required: true, message: '请选择入职日期', trigger: 'change' }
  ],
  status: [
    { required: true, message: '请选择状态', trigger: 'change' }
  ]
}

// 获取员工列表
const fetchEmployeeList = async () => {
  loading.value = true
  try {
    const res = await getEmployeeList({
      page: pagination.current,
      size: pagination.pageSize,
      keyword: searchKeyword.value
    })
    employeeList.value = res.data.records
    pagination.total = res.data.total
  } catch (error) {
    // 错误已在拦截器中处理
  } finally {
    loading.value = false
  }
}

// 搜索
const handleSearch = () => {
  pagination.current = 1
  fetchEmployeeList()
}

// 表格分页变化
const handleTableChange = (pag) => {
  pagination.current = pag.current
  pagination.pageSize = pag.pageSize
  fetchEmployeeList()
}

// 新增员工
const handleAdd = () => {
  isEdit.value = false
  modalTitle.value = '新增员工'
  resetForm()
  modalVisible.value = true
}

// 编辑员工
const handleEdit = (record) => {
  isEdit.value = true
  editId.value = record.id
  modalTitle.value = '编辑员工'
  
  // 填充表单
  formState.name = record.name
  formState.email = record.email
  formState.phone = record.phone
  formState.department = record.department
  formState.position = record.position
  formState.hireDate = record.hireDate ? dayjs(record.hireDate) : null
  formState.status = record.status
  
  modalVisible.value = true
}

// 删除员工
const handleDelete = (record) => {
  Modal.confirm({
    title: '确认删除',
    content: `确定要删除员工 "${record.name}" 吗？此操作不可恢复。`,
    okText: '确认',
    cancelText: '取消',
    okType: 'danger',
    onOk: async () => {
      try {
        await deleteEmployee(record.id)
        message.success('员工删除成功')
        fetchEmployeeList()
      } catch (error) {
        // 错误已在拦截器中处理
      }
    }
  })
}

// 对话框确定
const handleModalOk = async () => {
  try {
    await formRef.value.validate()
    modalLoading.value = true
    
    const data = {
      ...formState,
      hireDate: formState.hireDate ? formState.hireDate.format('YYYY-MM-DD') : null
    }
    
    if (isEdit.value) {
      await updateEmployee(editId.value, data)
      message.success('员工更新成功')
    } else {
      await createEmployee(data)
      message.success('员工创建成功')
    }
    
    modalVisible.value = false
    fetchEmployeeList()
  } catch (error) {
    // 表单验证失败或请求失败
  } finally {
    modalLoading.value = false
  }
}

// 对话框取消
const handleModalCancel = () => {
  resetForm()
}

// 重置表单
const resetForm = () => {
  formState.name = ''
  formState.email = ''
  formState.phone = ''
  formState.department = ''
  formState.position = ''
  formState.hireDate = null
  formState.status = 1
  formRef.value?.resetFields()
}

// 退出登录
const handleLogout = () => {
  Modal.confirm({
    title: '确认退出',
    content: '确定要退出登录吗？',
    okText: '确认',
    cancelText: '取消',
    onOk: () => {
      userStore.logout()
      message.success('已退出登录')
      router.push('/login')
    }
  })
}

onMounted(() => {
  fetchEmployeeList()
})
</script>

<style scoped>
.employee-container {
  min-height: 100vh;
  background: #f0f2f5;
}

.header {
  background: white;
  padding: 0 24px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.06);
  display: flex;
  align-items: center;
  justify-content: space-between;
  height: 64px;
}

.header-title {
  font-size: 20px;
  font-weight: 600;
  color: #1f2937;
  margin: 0;
}

.header-user {
  display: flex;
  align-items: center;
  gap: 16px;
}

.username {
  color: #6b7280;
  font-size: 14px;
}

.main-content {
  padding: 24px;
}

.content-card {
  border-radius: 12px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
}

.toolbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.employee-table {
  margin-top: 16px;
}

:deep(.ant-table) {
  border-radius: 8px;
}

:deep(.ant-table-thead > tr > th) {
  background: #fafafa;
  font-weight: 600;
}

:deep(.ant-table-tbody > tr:hover > td) {
  background: #f5f7fa;
}

:deep(.ant-btn-primary) {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border: none;
  transition: all 0.3s;
}

:deep(.ant-btn-primary:hover) {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
}

.employee-form {
  margin-top: 24px;
}

:deep(.ant-modal-header) {
  border-bottom: 1px solid #f0f0f0;
  padding: 16px 24px;
}

:deep(.ant-modal-title) {
  font-size: 18px;
  font-weight: 600;
}
</style>
