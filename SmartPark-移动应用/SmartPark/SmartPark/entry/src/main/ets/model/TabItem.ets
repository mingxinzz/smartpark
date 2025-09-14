export interface TabItem{
  icon:Resource;//图标
  icon_selected:Resource;
  title:string;//标题
  id:number
}

export enum TabID{
  STATE=0,
  MANAGE=1,
  MINE=2
}

export const TabItemList: TabItem[]=[
  {
    icon: $r('app.media.view'),
    icon_selected: $r('app.media.view'),
    title: '园区状态',
    id: TabID.STATE
  },
  {
    icon: $r('app.media.manage'),
    icon_selected: $r('app.media.manage'),
    title: '设备管理',
    id: TabID.MANAGE
  },
  {
    icon: $r('app.media.mine'),
    icon_selected: $r('app.media.mine'),
    title: '我的',
    id: TabID.MINE
  }
  ]


