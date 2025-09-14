export interface InfoItem{
  id:string;
  title:string;
  icon?:Resource;
}
export const MineItemList:InfoItem[]=[
  {
    id:'1',
    title:'个人资料',
  },
  {
    id:'2',
    title:'账号与安全',
  },
  {
    id:'3',
    title:'检查更新',
  },
  {
    id:'4',
    title:'关于',
  }
]