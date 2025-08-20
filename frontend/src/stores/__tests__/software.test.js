import { describe, it, expect, beforeEach, vi } from 'vitest'
import { setActivePinia, createPinia } from 'pinia'
import { useSoftwareStore } from '../software'
import axios from 'axios'

// Mock axios
vi.mock('axios')
const mockedAxios = vi.mocked(axios)

describe('Software Store', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    vi.clearAllMocks()
  })

  it('should initialize with default state', () => {
    const store = useSoftwareStore()
    
    expect(store.softwareList).toEqual([])
    expect(store.categories).toEqual([])
    expect(store.selectedSoftware).toEqual([])
    expect(store.loading).toBe(false)
    expect(store.searchKeyword).toBe('')
    expect(store.selectedCategory).toBe('')
    expect(store.selectedOs).toBe('windows')
    expect(store.installPath).toBe('C:\\DevEnv')
  })

  it('should fetch software list successfully', async () => {
    const store = useSoftwareStore()
    const mockSoftwareList = [
      {
        id: 1,
        name: 'jdk',
        displayName: 'Java Development Kit',
        category: 'Runtime',
        osSupport: 'windows,linux,macos'
      }
    ]

    mockedAxios.get.mockResolvedValueOnce({
      data: {
        code: 200,
        data: mockSoftwareList
      }
    })

    await store.fetchSoftwareList()

    expect(store.softwareList).toEqual(mockSoftwareList)
    expect(store.loading).toBe(false)
    expect(mockedAxios.get).toHaveBeenCalledWith('/software')
  })

  it('should handle fetch software list error', async () => {
    const store = useSoftwareStore()

    mockedAxios.get.mockRejectedValueOnce(new Error('Network error'))

    await expect(store.fetchSoftwareList()).rejects.toThrow('Network error')
    expect(store.loading).toBe(false)
  })

  it('should fetch categories successfully', async () => {
    const store = useSoftwareStore()
    const mockCategories = ['Runtime', 'IDE', 'Database']

    mockedAxios.get.mockResolvedValueOnce({
      data: {
        code: 200,
        data: mockCategories
      }
    })

    await store.fetchCategories()

    expect(store.categories).toEqual(mockCategories)
    expect(mockedAxios.get).toHaveBeenCalledWith('/software/categories')
  })

  it('should search software successfully', async () => {
    const store = useSoftwareStore()
    const mockSearchResults = [
      {
        id: 1,
        name: 'jdk',
        displayName: 'Java Development Kit',
        category: 'Runtime'
      }
    ]

    mockedAxios.get.mockResolvedValueOnce({
      data: {
        code: 200,
        data: mockSearchResults
      }
    })

    await store.searchSoftware('Java')

    expect(store.softwareList).toEqual(mockSearchResults)
    expect(mockedAxios.get).toHaveBeenCalledWith('/software/search', {
      params: { keyword: 'Java' }
    })
  })

  it('should add software to selection', () => {
    const store = useSoftwareStore()
    const software = {
      id: 1,
      name: 'jdk',
      displayName: 'Java Development Kit',
      category: 'Runtime',
      latestVersion: { version: '17.0.9' }
    }

    store.addSoftware(software)

    expect(store.selectedSoftware).toHaveLength(1)
    expect(store.selectedSoftware[0]).toEqual({
      id: 1,
      name: 'jdk',
      displayName: 'Java Development Kit',
      version: '17.0.9',
      category: 'Runtime'
    })
  })

  it('should not add duplicate software', () => {
    const store = useSoftwareStore()
    const software = {
      id: 1,
      name: 'jdk',
      displayName: 'Java Development Kit',
      category: 'Runtime',
      latestVersion: { version: '17.0.9' }
    }

    store.addSoftware(software)
    store.addSoftware(software) // 尝试添加重复软件

    expect(store.selectedSoftware).toHaveLength(1)
  })

  it('should remove software from selection', () => {
    const store = useSoftwareStore()
    const software = {
      id: 1,
      name: 'jdk',
      displayName: 'Java Development Kit',
      category: 'Runtime',
      latestVersion: { version: '17.0.9' }
    }

    store.addSoftware(software)
    expect(store.selectedSoftware).toHaveLength(1)

    store.removeSoftware(1)
    expect(store.selectedSoftware).toHaveLength(0)
  })

  it('should update software version', () => {
    const store = useSoftwareStore()
    const software = {
      id: 1,
      name: 'jdk',
      displayName: 'Java Development Kit',
      category: 'Runtime',
      latestVersion: { version: '17.0.9' }
    }

    store.addSoftware(software)
    store.updateSoftwareVersion(1, '11.0.21')

    expect(store.selectedSoftware[0].version).toBe('11.0.21')
  })

  it('should clear selected software', () => {
    const store = useSoftwareStore()
    const software = {
      id: 1,
      name: 'jdk',
      displayName: 'Java Development Kit',
      category: 'Runtime',
      latestVersion: { version: '17.0.9' }
    }

    store.addSoftware(software)
    expect(store.selectedSoftware).toHaveLength(1)

    store.clearSelectedSoftware()
    expect(store.selectedSoftware).toHaveLength(0)
  })

  it('should generate script successfully', async () => {
    const store = useSoftwareStore()
    const mockScript = {
      scriptContent: '# Test script',
      fileName: 'devenv_install.ps1',
      executionGuide: 'Run as administrator'
    }

    // 添加软件到选择列表
    store.selectedSoftware = [{
      id: 1,
      name: 'jdk',
      displayName: 'Java Development Kit',
      version: '17.0.9',
      category: 'Runtime'
    }]
    store.installPath = 'C:\\DevEnv'

    mockedAxios.post.mockResolvedValueOnce({
      data: {
        code: 200,
        data: mockScript
      }
    })

    const result = await store.generateScript()

    expect(result).toEqual(mockScript)
    expect(store.generatedScript).toEqual(mockScript)
    expect(mockedAxios.post).toHaveBeenCalledWith('/script/generate', {
      os: 'windows',
      softwareList: store.selectedSoftware,
      installPath: 'C:\\DevEnv',
      options: store.scriptOptions
    })
  })

  it('should filter software by category', () => {
    const store = useSoftwareStore()
    store.softwareList = [
      { id: 1, category: 'Runtime', osSupport: 'windows,linux,macos' },
      { id: 2, category: 'IDE', osSupport: 'windows,linux,macos' },
      { id: 3, category: 'Runtime', osSupport: 'windows,linux,macos' }
    ]
    store.selectedCategory = 'Runtime'

    const filtered = store.filteredSoftware
    expect(filtered).toHaveLength(2)
    expect(filtered.every(s => s.category === 'Runtime')).toBe(true)
  })

  it('should filter software by OS', () => {
    const store = useSoftwareStore()
    store.softwareList = [
      { id: 1, category: 'Runtime', osSupport: 'windows,linux' },
      { id: 2, category: 'IDE', osSupport: 'linux,macos' },
      { id: 3, category: 'Runtime', osSupport: 'windows,macos' }
    ]
    store.selectedOs = 'windows'

    const filtered = store.filteredSoftware
    expect(filtered).toHaveLength(2)
    expect(filtered.every(s => s.osSupport.includes('windows'))).toBe(true)
  })

  it('should filter software by search keyword', () => {
    const store = useSoftwareStore()
    store.softwareList = [
      { id: 1, displayName: 'Java Development Kit', description: 'Java runtime', osSupport: 'windows,linux,macos' },
      { id: 2, displayName: 'Node.js', description: 'JavaScript runtime', osSupport: 'windows,linux,macos' },
      { id: 3, displayName: 'Python', description: 'Python interpreter', osSupport: 'windows,linux,macos' }
    ]
    store.searchKeyword = 'java'

    const filtered = store.filteredSoftware
    expect(filtered).toHaveLength(2) // Java Development Kit 和 JavaScript runtime
  })

  it('should set selected OS and update install path', () => {
    const store = useSoftwareStore()

    store.setSelectedOs('linux')
    expect(store.selectedOs).toBe('linux')
    expect(store.installPath).toBe('/opt/devenv')

    store.setSelectedOs('macos')
    expect(store.selectedOs).toBe('macos')
    expect(store.installPath).toBe('/Applications/DevEnv')

    store.setSelectedOs('windows')
    expect(store.selectedOs).toBe('windows')
    expect(store.installPath).toBe('C:\\DevEnv')
  })

  it('should check if can generate script', () => {
    const store = useSoftwareStore()

    // 没有选择软件时不能生成脚本
    expect(store.canGenerateScript).toBe(false)

    // 添加软件后可以生成脚本
    store.selectedSoftware = [{
      id: 1,
      name: 'jdk',
      displayName: 'Java Development Kit',
      version: '17.0.9',
      category: 'Runtime'
    }]
    store.installPath = 'C:\\DevEnv'
    expect(store.canGenerateScript).toBe(true)

    // 没有安装路径时不能生成脚本
    store.installPath = ''
    expect(store.canGenerateScript).toBe(false)
  })
})
